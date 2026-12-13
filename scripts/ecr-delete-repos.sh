service_names=(
  "api-gateway"
  "dashboard-api"
  "inventory-service"
  "notification-service"
  "order-service"
  "payment-service"
  "scheduler"
  "shipping-service"
  "worker"
)

for service in ${service_names[@]}; do
  aws ecr delete-repository --repository-name $service --force
done