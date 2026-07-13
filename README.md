# Core Cloud SQS Terraform Module

Use this module to provision a single SQS queue with optional FIFO, DLQ, queue policy, and KMS encryption in a platform-standard pattern.

## Features

- Standard and FIFO queues
- Optional dead-letter queue redrive policy
- Optional queue policy (custom JSON or generated default)
- Optional customer-managed KMS key creation
- Optional use of an existing KMS key
- Platform standard cost-centre tagging

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| aws | ~> 5.40 |

## Providers

| Name | Version |
|------|---------|
| aws | ~> 5.40 |

## Resources

- aws_sqs_queue
- aws_sqs_queue_policy (optional)
- aws_kms_key (optional)
- aws_kms_alias (optional)

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | A descriptive name for the SQS queue. FIFO queues must end with .fifo | string | n/a | yes |
| policy | Queue policy JSON, empty to disable, or "default" for generated policy | string | "" | no |
| tags | Tags to be applied to resources. Must include all mandatory keys: account-code, cost-centre, portfolio-id, project-id, service-id, environment-type, owner-business, budget-holder | map(string) | n/a | yes |
| visibility_timeout_seconds | Queue visibility timeout | number | 30 | no |
| message_retention_seconds | Queue retention period | number | 345600 | no |
| max_message_size | Max message size | number | 262144 | no |
| delay_seconds | Queue delivery delay | number | 0 | no |
| receive_wait_time_seconds | Long polling wait time | number | 0 | no |
| fifo_queue | Whether to create a FIFO queue | bool | false | no |
| deduplication_scope | FIFO deduplication scope | string | "queue" | no |
| fifo_throughput_limit | FIFO throughput mode | string | "perQueue" | no |
| content_based_deduplication | FIFO content-based deduplication | bool | false | no |
| kms_alias | Create and use a customer-managed key alias | string | "" | no |
| kms_key | Existing key ID or ARN to use when kms_alias is not set | string | "" | no |
| redrive_arn | Dead-letter queue ARN for redrive policy | string | "" | no |
| max_receive_count | Redrive max receives before DLQ | number | 10 | no |
| kms_key_policy | Optional JSON policy for created KMS key | string | "" | no |

## Outputs

- queue_id
- queue_arn
- queue_name
- queue_url
- kms_key
- kms_key_arn (returns created key ARN, or the supplied `kms_key` value)

## Usage

### Basic queue

```hcl
module "sqs" {
  source      = "github.com/your-org/core-cloud-sqs-tf-module"
  name        = "orders-events"
  tags = {
    account-code     = "ac-001"
    cost-centre      = "cc-001"
    portfolio-id     = "pf-001"
    project-id       = "pr-001"
    service-id       = "orders"
    environment-type = "dev"
    owner-business   = "platform"
    budget-holder    = "engineering"
  }
}
```

### FIFO queue

```hcl
module "sqs" {
  source                      = "github.com/your-org/core-cloud-sqs-tf-module"
  name                        = "orders-events.fifo"
  tags = {
    account-code     = "ac-001"
    cost-centre      = "cc-001"
    portfolio-id     = "pf-001"
    project-id       = "pr-001"
    service-id       = "orders"
    environment-type = "dev"
    owner-business   = "platform"
    budget-holder    = "engineering"
  }
  fifo_queue                  = true
  content_based_deduplication = true
}
```

### Queue with dead-letter queue

```hcl
module "sqs" {
  source      = "github.com/your-org/core-cloud-sqs-tf-module"
  name        = "orders-events"
  tags = {
    account-code     = "ac-001"
    cost-centre      = "cc-001"
    portfolio-id     = "pf-001"
    project-id       = "pr-001"
    service-id       = "orders"
    environment-type = "dev"
    owner-business   = "platform"
    budget-holder    = "engineering"
  }
  redrive_arn       = "arn:aws:sqs:eu-west-2:111122223333:orders-events-dlq"
  max_receive_count = 5
}
```

### Queue with customer-managed KMS key

```hcl
module "sqs" {
  source      = "github.com/your-org/core-cloud-sqs-tf-module"
  name        = "orders-events"
  tags = {
    account-code     = "ac-001"
    cost-centre      = "cc-001"
    portfolio-id     = "pf-001"
    project-id       = "pr-001"
    service-id       = "orders"
    environment-type = "dev"
    owner-business   = "platform"
    budget-holder    = "engineering"
  }
  kms_alias = "orders-events-sqs"
}
```

### Queue with module default policy

```hcl
module "sqs" {
  source      = "github.com/your-org/core-cloud-sqs-tf-module"
  name        = "orders-events"
  tags = {
    account-code     = "ac-001"
    cost-centre      = "cc-001"
    portfolio-id     = "pf-001"
    project-id       = "pr-001"
    service-id       = "orders"
    environment-type = "dev"
    owner-business   = "platform"
    budget-holder    = "engineering"
  }
  policy = "default"
}
```

## Module Guidance

- `kms_alias` takes precedence over `kms_key` when both are provided.
- The module applies `var.tags` directly to supported resources.
- Additional non-mandatory tags can still be supplied in `tags`.

## Scope Boundaries

- Principal access management is handled outside this module using Identity Center roles and external IAM policies.

## Testing

- `terraform fmt -recursive`
- `terraform init -backend=false`
- `terraform validate`
- `terraform test` (module test scenarios in tests/)
