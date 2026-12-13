package main

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	awsconfig "github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/sqs"
	"github.com/aws/aws-sdk-go-v2/service/sqs/types"
)

// Event represents a message from SQS
type Event struct {
	Type      string                 `json:"type"`
	Payload   map[string]interface{} `json:"payload"`
	Timestamp string                 `json:"timestamp"`
}

func main() {
	sqsQueue := os.Getenv("SQS_QUEUE_URL")
	if sqsQueue == "" {
		log.Fatal("SQS_QUEUE_URL is required")
	}

	// Internal service URLs for event-driven calls
	services := map[string]string{
		"inventory":    getEnv("INVENTORY_SERVICE_URL", "http://inventory-service:8082"),
		"payment":      getEnv("PAYMENT_SERVICE_URL", "http://payment-service:8083"),
		"notification": getEnv("NOTIFICATION_SERVICE_URL", "http://notification-service:8084"),
		"shipping":     getEnv("SHIPPING_SERVICE_URL", "http://shipping-service:8085"),
		"order":        getEnv("ORDER_SERVICE_URL", "http://order-service:8081"),
	}

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	awsCfg, err := awsconfig.LoadDefaultConfig(ctx)
	if err != nil {
		log.Fatalf("failed to load AWS config: %v", err)
	}
	sqsClient := sqs.NewFromConfig(awsCfg)

	// Health check endpoint
	go func() {
		mux := http.NewServeMux()
		mux.HandleFunc("/livez", func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(http.StatusOK) })
		mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "application/json")
			json.NewEncoder(w).Encode(map[string]string{"status": "ok", "service": "worker"})
		})
		port := getEnv("HEALTH_PORT", "8090")
		log.Printf("Worker health check on :%s", port)
		http.ListenAndServe(":"+port, mux)
	}()

	// Graceful shutdown
	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, syscall.SIGINT, syscall.SIGTERM)
	go func() {
		<-sigChan
		log.Println("Shutting down worker...")
		cancel()
	}()

	log.Println("Worker started, polling SQS for events...")
	pollAndProcess(ctx, sqsClient, sqsQueue, services)
}

func pollAndProcess(ctx context.Context, sqsClient *sqs.Client, queueURL string, services map[string]string) {
	client := &http.Client{Timeout: 10 * time.Second}

	for {
		select {
		case <-ctx.Done():
			log.Println("Worker stopped")
			return
		default:
			messages := receiveSQSMessages(ctx, sqsClient, queueURL)

			for _, msg := range messages {
				var event Event
				if err := json.Unmarshal([]byte(aws.ToString(msg.Body)), &event); err != nil {
					log.Printf("Failed to parse event: %v", err)
					continue
				}

				log.Printf("Processing event: %s", event.Type)

				if err := handleEvent(client, services, event); err != nil {
					log.Printf("Failed to handle event %s: %v", event.Type, err)
					// In production: don't delete from SQS, let it retry or go to DLQ
					continue
				}

				log.Printf("Successfully processed: %s", event.Type)

				if _, err := sqsClient.DeleteMessage(ctx, &sqs.DeleteMessageInput{
					QueueUrl:      aws.String(queueURL),
					ReceiptHandle: msg.ReceiptHandle,
				}); err != nil {
					log.Printf("Failed to delete message from SQS: %v", err)
				}
			}
		}
	}
}

// handleEvent returns an error only for transient failures (network, 5xx) so SQS redelivers;
// business rejections (4xx) are handled in place and the message is acknowledged.
func handleEvent(client *http.Client, services map[string]string, event Event) error {
	p := event.Payload

	switch event.Type {

	case "order.created":
		return onOrderCreated(client, services, p)

	case "payment.completed":
		orderID := intFrom(p, "order_id")
		customer := strFrom(p, "customer_id")
		if err := updateOrderStatus(client, services, orderID, "confirmed"); err != nil {
			return err
		}
		return sendNotification(client, services, customer, "order_confirmed", map[string]interface{}{
			"OrderID":      orderID,
			"CustomerName": customer,
			"Total":        p["amount"],
			"Currency":     p["currency"],
		})

	case "payment.failed":
		orderID := intFrom(p, "order_id")
		// Cancelling triggers order.status_changed, which releases the reservation.
		if err := updateOrderStatus(client, services, orderID, "cancelled"); err != nil {
			return err
		}
		return sendNotification(client, services, strFrom(p, "customer_id"), "payment_failed", map[string]interface{}{
			"OrderID": orderID,
		})

	case "order.status_changed":
		return onOrderStatusChanged(client, services, intFrom(p, "order_id"), strFrom(p, "new_status"))

	case "shipment.in_transit":
		return updateOrderStatus(client, services, intFrom(p, "order_id"), "shipped")

	case "shipment.delivered":
		return updateOrderStatus(client, services, intFrom(p, "order_id"), "delivered")

	default:
		log.Printf("  -> No handler for event type: %s (skipping)", event.Type)
	}

	return nil
}

func onOrderCreated(client *http.Client, services map[string]string, p map[string]interface{}) error {
	orderID := intFrom(p, "order_id")

	var items []struct {
		ProductID string `json:"product_id"`
		Quantity  int    `json:"quantity"`
	}
	raw, _ := json.Marshal(p["items"])
	if orderID == 0 || json.Unmarshal(raw, &items) != nil {
		log.Printf("  -> Malformed order.created payload, dropping")
		return nil
	}

	status, _, err := call(client, http.MethodPost, services["inventory"]+"/reserve", map[string]interface{}{
		"order_id": orderID,
		"items":    items,
	})
	if err != nil {
		return err
	}
	if status != http.StatusCreated {
		log.Printf("  -> Reservation rejected (HTTP %d) for order %d, cancelling", status, orderID)
		return updateOrderStatus(client, services, orderID, "cancelled")
	}

	status, _, err = call(client, http.MethodPost, services["payment"]+"/charge", map[string]interface{}{
		"order_id":    orderID,
		"customer_id": strFrom(p, "customer_id"),
		"amount":      p["total"],
		"currency":    p["currency"],
		"method":      "card",
	})
	if err != nil {
		// Undo the reservation so the redelivered message can reserve again.
		if rerr := releaseInventory(client, services, orderID); rerr != nil {
			log.Printf("  -> Release after charge error failed: %v", rerr)
		}
		return err
	}

	switch status {
	case http.StatusCreated, http.StatusPaymentRequired:
		// payment.completed / payment.failed events drive the rest.
		return nil
	default:
		log.Printf("  -> Charge rejected (HTTP %d) for order %d, cancelling", status, orderID)
		return updateOrderStatus(client, services, orderID, "cancelled")
	}
}

func onOrderStatusChanged(client *http.Client, services map[string]string, orderID int, newStatus string) error {
	switch newStatus {
	case "confirmed":
		return updateOrderStatus(client, services, orderID, "processing")

	case "processing":
		customer, _, _, err := getOrder(client, services, orderID)
		if err != nil || customer == "" {
			return err
		}
		// Orders carry no address, so the customer id stands in as recipient.
		status, _, err := call(client, http.MethodPost, services["shipping"]+"/shipments", map[string]interface{}{
			"order_id":       orderID,
			"recipient_name": customer,
		})
		if err != nil {
			return err
		}
		if status != http.StatusCreated {
			log.Printf("  -> Shipment for order %d rejected (HTTP %d)", orderID, status)
		}

	case "shipped", "delivered":
		customer, _, _, err := getOrder(client, services, orderID)
		if err != nil || customer == "" {
			return err
		}
		return sendNotification(client, services, customer, "order_"+newStatus, map[string]interface{}{
			"OrderID": orderID,
		})

	case "cancelled":
		if err := releaseInventory(client, services, orderID); err != nil {
			return err
		}
		return refundOrderPayments(client, services, orderID)
	}

	return nil
}

func refundOrderPayments(client *http.Client, services map[string]string, orderID int) error {
	status, body, err := call(client, http.MethodGet, fmt.Sprintf("%s/payments?order_id=%d", services["payment"], orderID), nil)
	if err != nil {
		return err
	}
	if status != http.StatusOK {
		log.Printf("  -> Payment lookup for order %d failed (HTTP %d)", orderID, status)
		return nil
	}

	var payments []struct {
		ID     string `json:"id"`
		Status string `json:"status"`
	}
	if err := json.Unmarshal(body, &payments); err != nil {
		log.Printf("  -> Unreadable payment list for order %d: %v", orderID, err)
		return nil
	}

	// Only completed charges are refundable; refunded ones flip status, so redelivery is safe.
	for _, pay := range payments {
		if pay.Status != "completed" {
			continue
		}
		status, _, err := call(client, http.MethodPost, services["payment"]+"/refund", map[string]interface{}{
			"payment_id": pay.ID,
			"reason":     "order cancelled",
		})
		if err != nil {
			return err
		}
		if status != http.StatusOK {
			log.Printf("  -> Refund of %s rejected (HTTP %d)", pay.ID, status)
		}
	}
	return nil
}

func releaseInventory(client *http.Client, services map[string]string, orderID int) error {
	_, _, err := call(client, http.MethodPost, services["inventory"]+"/release", map[string]interface{}{
		"order_id": orderID,
	})
	return err
}

func updateOrderStatus(client *http.Client, services map[string]string, orderID int, newStatus string) error {
	status, _, err := call(client, http.MethodPut, services["order"]+"/status", map[string]interface{}{
		"order_id":   orderID,
		"new_status": newStatus,
	})
	if err != nil {
		return err
	}
	if status != http.StatusOK {
		// 409 means the order already moved past this state; redelivery must not loop on it.
		log.Printf("  -> Order %d -> %s not applied (HTTP %d)", orderID, newStatus, status)
	}
	return nil
}

func sendNotification(client *http.Client, services map[string]string, recipient, template string, data map[string]interface{}) error {
	if recipient == "" {
		log.Printf("  -> No recipient for %s, skipping", template)
		return nil
	}
	status, _, err := call(client, http.MethodPost, services["notification"]+"/send", map[string]interface{}{
		"recipient": recipient,
		"channel":   "email",
		"template":  template,
		"data":      data,
	})
	if err != nil {
		return err
	}
	if status != http.StatusCreated {
		log.Printf("  -> Notification %s rejected (HTTP %d)", template, status)
	}
	return nil
}

func getOrder(client *http.Client, services map[string]string, orderID int) (customer string, total float64, currency string, err error) {
	status, body, err := call(client, http.MethodGet, fmt.Sprintf("%s/%d", services["order"], orderID), nil)
	if err != nil {
		return "", 0, "", err
	}
	if status != http.StatusOK {
		log.Printf("  -> Order %d not found (HTTP %d)", orderID, status)
		return "", 0, "", nil
	}
	var o struct {
		CustomerID string  `json:"customer_id"`
		Total      float64 `json:"total"`
		Currency   string  `json:"currency"`
	}
	if err := json.Unmarshal(body, &o); err != nil {
		return "", 0, "", nil
	}
	return o.CustomerID, o.Total, o.Currency, nil
}

// call returns an error for transport failures and 5xx so the caller retries via SQS.
func call(client *http.Client, method, url string, body interface{}) (int, []byte, error) {
	var reader io.Reader
	if body != nil {
		b, err := json.Marshal(body)
		if err != nil {
			return 0, nil, err
		}
		reader = bytes.NewReader(b)
	}

	req, err := http.NewRequest(method, url, reader)
	if err != nil {
		return 0, nil, err
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := client.Do(req)
	if err != nil {
		return 0, nil, err
	}
	defer resp.Body.Close()

	data, _ := io.ReadAll(resp.Body)
	if resp.StatusCode >= http.StatusInternalServerError {
		return resp.StatusCode, data, fmt.Errorf("%s %s: HTTP %d", method, url, resp.StatusCode)
	}
	return resp.StatusCode, data, nil
}

func intFrom(m map[string]interface{}, key string) int {
	f, _ := m[key].(float64)
	return int(f)
}

func strFrom(m map[string]interface{}, key string) string {
	s, _ := m[key].(string)
	return s
}

func receiveSQSMessages(ctx context.Context, client *sqs.Client, queueURL string) []types.Message {
	out, err := client.ReceiveMessage(ctx, &sqs.ReceiveMessageInput{
		QueueUrl:            aws.String(queueURL),
		MaxNumberOfMessages: 10,
		WaitTimeSeconds:     20,
	})
	if err != nil {
		if errors.Is(err, context.Canceled) {
			return nil
		}
		log.Printf("Failed to receive messages from SQS: %v", err)
		time.Sleep(2 * time.Second)
		return nil
	}
	return out.Messages
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
