output "queue_id" {
  description = "ID of the created queue"
  value       = aws_sqs_queue.this.id
}

output "queue_arn" {
  description = "ARN of the created queue"
  value       = aws_sqs_queue.this.arn
}

output "queue_name" {
  description = "Name of the created queue"
  value       = aws_sqs_queue.this.name
}

output "queue_url" {
  description = "URL of the created queue"
  value       = aws_sqs_queue.this.url
}

output "kms_key" {
  description = "The KMS key generated for the queue when kms_alias is set"
  value       = try(aws_kms_key.this[0].key_id, "")
}

output "kms_key_arn" {
  description = "KMS key ARN when encryption is enabled"
  value       = try(aws_kms_key.this[0].arn, trimspace(var.kms_key) != "" ? var.kms_key : "")
}
