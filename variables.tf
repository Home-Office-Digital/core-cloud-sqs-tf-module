variable "name" {
  description = "A descriptive name for the SQS queue. FIFO queues must end with .fifo"
  type        = string

  validation {
    condition     = !var.fifo_queue || can(regex("\\.fifo$", var.name))
    error_message = "When fifo_queue is true, name must end with .fifo."
  }
}

variable "policy" {
  description = "Queue policy JSON. Set to empty string to skip queue policy creation, or 'default' to use the module default policy"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to be applied to resources"
  type        = map(string)

  validation {
    condition = alltrue([
      contains(keys(var.tags), "account-code"),
      contains(keys(var.tags), "cost-centre"),
      contains(keys(var.tags), "portfolio-id"),
      contains(keys(var.tags), "project-id"),
      contains(keys(var.tags), "service-id"),
      contains(keys(var.tags), "environment-type"),
      contains(keys(var.tags), "owner-business"),
      contains(keys(var.tags), "budget-holder")
    ])
    error_message = "Tags must include all mandatory fields."
  }
}

variable "visibility_timeout_seconds" {
  description = "Visibility timeout for the queue in seconds"
  type        = number
  default     = 30

  validation {
    condition     = var.visibility_timeout_seconds >= 0 && var.visibility_timeout_seconds <= 43200
    error_message = "visibility_timeout_seconds must be between 0 and 43200."
  }
}

variable "message_retention_seconds" {
  description = "How long SQS retains messages in seconds"
  type        = number
  default     = 345600

  validation {
    condition     = var.message_retention_seconds >= 60 && var.message_retention_seconds <= 1209600
    error_message = "message_retention_seconds must be between 60 and 1209600."
  }
}

variable "max_message_size" {
  description = "Maximum message size in bytes"
  type        = number
  default     = 262144

  validation {
    condition     = var.max_message_size >= 1024 && var.max_message_size <= 262144
    error_message = "max_message_size must be between 1024 and 262144."
  }
}

variable "delay_seconds" {
  description = "Delivery delay for all queue messages in seconds"
  type        = number
  default     = 0

  validation {
    condition     = var.delay_seconds >= 0 && var.delay_seconds <= 900
    error_message = "delay_seconds must be between 0 and 900."
  }
}

variable "receive_wait_time_seconds" {
  description = "Long polling wait time in seconds"
  type        = number
  default     = 0

  validation {
    condition     = var.receive_wait_time_seconds >= 0 && var.receive_wait_time_seconds <= 20
    error_message = "receive_wait_time_seconds must be between 0 and 20."
  }
}

variable "fifo_queue" {
  description = "Set to true to create a FIFO queue"
  type        = bool
  default     = false
}

variable "deduplication_scope" {
  description = "For FIFO queues, whether deduplication occurs at queue or message-group level"
  type        = string
  default     = "queue"

  validation {
    condition     = contains(["queue", "messageGroup"], var.deduplication_scope)
    error_message = "deduplication_scope must be either 'queue' or 'messageGroup'."
  }
}

variable "fifo_throughput_limit" {
  description = "For FIFO queues, whether throughput applies per queue or per message group"
  type        = string
  default     = "perQueue"

  validation {
    condition     = contains(["perQueue", "perMessageGroupId"], var.fifo_throughput_limit)
    error_message = "fifo_throughput_limit must be either 'perQueue' or 'perMessageGroupId'."
  }
}

variable "content_based_deduplication" {
  description = "Enable content-based deduplication for FIFO queues"
  type        = bool
  default     = false
}

variable "kms_alias" {
  description = "KMS alias to create for queue encryption. When set, the module creates a customer-managed KMS key and alias"
  type        = string
  default     = ""
}

variable "kms_key" {
  description = "Existing KMS key ID or ARN to use for queue encryption when kms_alias is not set"
  type        = string
  default     = ""
}

variable "redrive_arn" {
  description = "Dead-letter queue ARN used for redrive policy"
  type        = string
  default     = ""
}

variable "max_receive_count" {
  description = "Maximum receives before a message moves to the dead-letter queue"
  type        = number
  default     = 10

  validation {
    condition     = var.max_receive_count >= 1 && var.max_receive_count <= 1000
    error_message = "max_receive_count must be between 1 and 1000."
  }
}

variable "kms_key_policy" {
  description = "Optional KMS key policy JSON applied only when kms_alias is set"
  type        = string
  default     = ""
}
