resource "aws_sqs_queue" "ecommerce" {
  name                       = var.queue_name
  message_retention_seconds  = var.message_retention_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds
  visibility_timeout_seconds = var.visibility_timeout_seconds
}

resource "aws_sqs_queue" "ecommerce_dlq" {
  name = var.dlq_name
}

resource "aws_sqs_queue_redrive_policy" "dlq" {
  queue_url = aws_sqs_queue.ecommerce.id
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.ecommerce_dlq.arn
    maxReceiveCount     = var.max_receive_count
  })
}