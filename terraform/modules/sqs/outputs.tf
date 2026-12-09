output "sqs_arn" {
    value = aws_sqs_queue.ecommerce.arn
    description = "Arn of SQS Queue" 
}