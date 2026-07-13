mock_provider "aws" {}

variables {
  tags = {
    "cost-centre"      = "cc-001"
    "account-code"     = "ac-001"
    "portfolio-id"     = "pf-001"
    "project-id"       = "pr-001"
    "service-id"       = "sv-001"
    "environment-type" = "dev"
    "owner-business"   = "platform"
    "budget-holder"    = "engineering"
  }
}

run "basic" {
  command = plan

  variables {
    name = "test-basic-queue"
  }

  assert {
    condition     = aws_sqs_queue.this.name == var.name
    error_message = "Expected queue name to match the provided name."
  }

  assert {
    condition     = aws_sqs_queue.this.visibility_timeout_seconds == 30
    error_message = "Expected default visibility_timeout_seconds to be 30."
  }

  assert {
    condition     = aws_sqs_queue.this.tags == var.tags
    error_message = "Queue tags must match the provided tags map exactly."
  }
}

run "fifo" {
  command = plan

  variables {
    name                        = "test-fifo-queue.fifo"
    fifo_queue                  = true
    content_based_deduplication = true
    deduplication_scope         = "messageGroup"
    fifo_throughput_limit       = "perMessageGroupId"
  }

  assert {
    condition     = aws_sqs_queue.this.fifo_queue
    error_message = "Expected fifo_queue to be true."
  }

  assert {
    condition     = aws_sqs_queue.this.content_based_deduplication
    error_message = "Expected content_based_deduplication to be true."
  }

  assert {
    condition = alltrue([
      aws_sqs_queue.this.deduplication_scope == "messageGroup",
      aws_sqs_queue.this.fifo_throughput_limit == "perMessageGroupId"
    ])
    error_message = "Expected FIFO-specific queue settings to match the provided values."
  }
}

run "redrive" {
  command = plan

  variables {
    name              = "test-redrive-queue"
    redrive_arn       = "arn:aws:sqs:eu-west-2:111122223333:test-redrive-dlq"
    max_receive_count = 7
  }

  assert {
    condition = alltrue([
      jsondecode(aws_sqs_queue.this.redrive_policy).deadLetterTargetArn == var.redrive_arn,
      jsondecode(aws_sqs_queue.this.redrive_policy).maxReceiveCount == var.max_receive_count
    ])
    error_message = "Expected redrive_policy to encode the provided DLQ ARN and max receive count."
  }
}

run "kms" {
  command = plan

  variables {
    name      = "test-encrypted-queue"
    kms_alias = "test-encrypted-queue"
  }

  assert {
    condition     = length(aws_kms_key.this) == 1
    error_message = "Expected a customer-managed KMS key to be created when kms_alias is set."
  }

  assert {
    condition     = aws_kms_key.this[0].tags == var.tags
    error_message = "KMS key tags must match the provided tags map exactly."
  }

  assert {
    condition     = length(aws_kms_alias.this) == 1
    error_message = "Expected a KMS alias to be created when kms_alias is set."
  }

  assert {
    condition     = aws_kms_alias.this[0].name == "alias/${var.kms_alias}"
    error_message = "Expected the created KMS alias name to match the requested alias."
  }

  assert {
    condition = alltrue([
      aws_kms_key.this[0].enable_key_rotation,
      aws_kms_key.this[0].deletion_window_in_days == 7
    ])
    error_message = "Expected the created KMS key to use the module's default rotation and deletion settings."
  }
}
