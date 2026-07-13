mock_provider "aws" {}

run "module_test_basic_plan" {
  command = plan

  variables {
    name        = "test-basic-queue"
    environment = "dev"
    cc_tags = {
      cost_centre      = "cc-001"
      account_code     = "ac-001"
      portfolio_id     = "pf-001"
      project_id       = "pr-001"
      service_id       = "sv-001"
      environment_type = "dev"
      owner_business   = "platform"
      budget_holder    = "engineering"
    }
  }

  assert {
    condition     = aws_sqs_queue.this.name == "test-basic-queue"
    error_message = "Expected queue name test-basic-queue was not set."
  }

  assert {
    condition     = aws_sqs_queue.this.visibility_timeout_seconds == 30
    error_message = "Expected default visibility_timeout_seconds to be 30."
  }

  assert {
    condition     = length(aws_sqs_queue.this.tags) == 8
    error_message = "Expected exactly 8 platform cc_tags on the queue."
  }

  assert {
    condition = jsonencode(aws_sqs_queue.this.tags) == jsonencode({
      "cost-centre"      = "cc-001"
      "account-code"     = "ac-001"
      "portfolio-id"     = "pf-001"
      "project-id"       = "pr-001"
      "service-id"       = "sv-001"
      "environment-type" = "dev"
      "owner-business"   = "platform"
      "budget-holder"    = "engineering"
    })
    error_message = "Queue tags do not match expected cc_tags mapping."
  }
}

run "module_test_fifo_plan" {
  command = plan

  variables {
    name        = "test-fifo-queue.fifo"
    environment = "dev"
    cc_tags = {
      cost_centre      = "cc-001"
      account_code     = "ac-001"
      portfolio_id     = "pf-001"
      project_id       = "pr-001"
      service_id       = "sv-001"
      environment_type = "dev"
      owner_business   = "platform"
      budget_holder    = "engineering"
    }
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
}

run "module_test_redrive_plan" {
  command = plan

  variables {
    name        = "test-redrive-queue"
    environment = "dev"
    cc_tags = {
      cost_centre      = "cc-001"
      account_code     = "ac-001"
      portfolio_id     = "pf-001"
      project_id       = "pr-001"
      service_id       = "sv-001"
      environment_type = "dev"
      owner_business   = "platform"
      budget_holder    = "engineering"
    }
    redrive_arn       = "arn:aws:sqs:eu-west-2:111122223333:test-redrive-dlq"
    max_receive_count = 7
  }

  assert {
    condition     = aws_sqs_queue.this.redrive_policy != null
    error_message = "Expected redrive_policy to be configured."
  }
}

run "module_test_encrypted_plan" {
  command = plan

  variables {
    name        = "test-encrypted-queue"
    environment = "dev"
    cc_tags = {
      cost_centre      = "cc-001"
      account_code     = "ac-001"
      portfolio_id     = "pf-001"
      project_id       = "pr-001"
      service_id       = "sv-001"
      environment_type = "dev"
      owner_business   = "platform"
      budget_holder    = "engineering"
    }
    kms_alias = "test-encrypted-queue"
  }

  assert {
    condition     = length(aws_kms_key.this) == 1
    error_message = "Expected a customer-managed KMS key to be created when kms_alias is set."
  }

  assert {
    condition     = length(aws_kms_key.this[0].tags) == 8
    error_message = "Expected exactly 8 platform cc_tags on the KMS key."
  }

  assert {
    condition = jsonencode(aws_kms_key.this[0].tags) == jsonencode({
      "cost-centre"      = "cc-001"
      "account-code"     = "ac-001"
      "portfolio-id"     = "pf-001"
      "project-id"       = "pr-001"
      "service-id"       = "sv-001"
      "environment-type" = "dev"
      "owner-business"   = "platform"
      "budget-holder"    = "engineering"
    })
    error_message = "KMS key tags do not match expected cc_tags mapping."
  }
}
