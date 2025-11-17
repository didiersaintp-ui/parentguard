output "sns_topic_arns" {
  description = "ARNs of SNS topics"
  value       = { for k, v in aws_sns_topic.topics : k => v.arn }
}

output "sqs_queue_urls" {
  description = "URLs of SQS queues"
  value       = { for k, v in aws_sqs_queue.queues : k => v.url }
}

output "sqs_queue_arns" {
  description = "ARNs of SQS queues"
  value       = { for k, v in aws_sqs_queue.queues : k => v.arn }
}

output "dlq_arns" {
  description = "ARNs of DLQs"
  value       = { for k, v in aws_sqs_queue.dlq : k => v.arn }
}

output "kms_key_id" {
  description = "KMS key ID for encryption"
  value       = aws_kms_key.messaging.id
}
