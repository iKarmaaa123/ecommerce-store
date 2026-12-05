variable "queue_name" {
  type        = string
  description = "Name of the main SQS queue"
}

variable "dlq_name" {
  type        = string
  description = "Name of the dead-letter queue"
}

variable "message_retention_seconds" {
  type        = number
  description = "Seconds SQS retains a message"
}

variable "receive_wait_time_seconds" {
  type        = number
  description = "Long polling wait time in seconds"
}

variable "visibility_timeout_seconds" {
  type        = number
  description = "Visibility timeout of the queue in seconds"
}

variable "max_receive_count" {
  type        = number
  description = "Receives before a message is moved to the dead-letter queue"
}
