locals {
  has_policy                  = trimspace(var.policy) != ""
  use_default_queue_policy    = var.policy == "default"
  has_redrive                 = trimspace(var.redrive_arn) != ""
  create_customer_managed_key = trimspace(var.kms_alias) != ""

  common_tags = {
    "cost-centre"      = var.cc_tags.cost_centre
    "account-code"     = var.cc_tags.account_code
    "portfolio-id"     = var.cc_tags.portfolio_id
    "project-id"       = var.cc_tags.project_id
    "service-id"       = var.cc_tags.service_id
    "environment-type" = var.cc_tags.environment_type
    "owner-business"   = var.cc_tags.owner_business
    "budget-holder"    = var.cc_tags.budget_holder
  }

  effective_kms_key_id = local.create_customer_managed_key ? aws_kms_key.this[0].key_id : (
    trimspace(var.kms_key) != "" ? var.kms_key : null
  )

}

data "aws_caller_identity" "current" {
  count = local.use_default_queue_policy ? 1 : 0
}

data "aws_region" "current" {
  count = local.use_default_queue_policy ? 1 : 0
}

resource "aws_kms_key" "this" {
  count = local.create_customer_managed_key ? 1 : 0

  deletion_window_in_days = 7
  enable_key_rotation     = true
  is_enabled              = true
  policy                  = trimspace(var.kms_key_policy) != "" ? var.kms_key_policy : null

  tags = local.common_tags
}

resource "aws_kms_alias" "this" {
  count = local.create_customer_managed_key ? 1 : 0

  name          = "alias/${var.kms_alias}"
  target_key_id = aws_kms_key.this[0].key_id
}

resource "aws_sqs_queue" "this" {
  name = var.name

  visibility_timeout_seconds        = var.visibility_timeout_seconds
  message_retention_seconds         = var.message_retention_seconds
  max_message_size                  = var.max_message_size
  delay_seconds                     = var.delay_seconds
  receive_wait_time_seconds         = var.receive_wait_time_seconds
  fifo_queue                        = var.fifo_queue
  deduplication_scope               = var.fifo_queue ? var.deduplication_scope : null
  fifo_throughput_limit             = var.fifo_queue ? var.fifo_throughput_limit : null
  content_based_deduplication       = var.fifo_queue ? var.content_based_deduplication : null
  kms_master_key_id                 = local.effective_kms_key_id
  kms_data_key_reuse_period_seconds = local.effective_kms_key_id != null ? 300 : null
  redrive_policy = local.has_redrive ? jsonencode({
    deadLetterTargetArn = var.redrive_arn
    maxReceiveCount     = var.max_receive_count
  }) : null

  tags = local.common_tags
}

resource "aws_sqs_queue_policy" "this" {
  count = local.has_policy ? 1 : 0

  queue_url = aws_sqs_queue.this.id
  policy    = local.use_default_queue_policy ? data.aws_iam_policy_document.default_queue_policy[0].json : var.policy
}

data "aws_iam_policy_document" "default_queue_policy" {
  count = local.use_default_queue_policy ? 1 : 0

  version = "2012-10-17"

  statement {
    sid    = "SQSPermissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current[0].account_id}:root"]
    }

    actions = ["SQS:*"]

    resources = [aws_sqs_queue.this.arn]

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sqs_queue.this.arn]
    }
  }
}
