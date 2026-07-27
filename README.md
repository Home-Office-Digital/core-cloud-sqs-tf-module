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
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.40 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.100.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_kms_alias.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_sqs_queue.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue) | resource |
| [aws_sqs_queue_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue_policy) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.default_queue_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_content_based_deduplication"></a> [content\_based\_deduplication](#input\_content\_based\_deduplication) | Enable content-based deduplication for FIFO queues | `bool` | `false` | no |
| <a name="input_deduplication_scope"></a> [deduplication\_scope](#input\_deduplication\_scope) | For FIFO queues, whether deduplication occurs at queue or message-group level | `string` | `"queue"` | no |
| <a name="input_delay_seconds"></a> [delay\_seconds](#input\_delay\_seconds) | Delivery delay for all queue messages in seconds | `number` | `0` | no |
| <a name="input_fifo_queue"></a> [fifo\_queue](#input\_fifo\_queue) | Set to true to create a FIFO queue | `bool` | `false` | no |
| <a name="input_fifo_throughput_limit"></a> [fifo\_throughput\_limit](#input\_fifo\_throughput\_limit) | For FIFO queues, whether throughput applies per queue or per message group | `string` | `"perQueue"` | no |
| <a name="input_kms_alias"></a> [kms\_alias](#input\_kms\_alias) | KMS alias to create for queue encryption. When set, the module creates a customer-managed KMS key and alias | `string` | `""` | no |
| <a name="input_kms_key"></a> [kms\_key](#input\_kms\_key) | Existing KMS key ID or ARN to use for queue encryption when kms\_alias is not set | `string` | `""` | no |
| <a name="input_kms_key_policy"></a> [kms\_key\_policy](#input\_kms\_key\_policy) | Optional KMS key policy JSON applied only when kms\_alias is set | `string` | `""` | no |
| <a name="input_max_message_size"></a> [max\_message\_size](#input\_max\_message\_size) | Maximum message size in bytes | `number` | `262144` | no |
| <a name="input_max_receive_count"></a> [max\_receive\_count](#input\_max\_receive\_count) | Maximum receives before a message moves to the dead-letter queue | `number` | `10` | no |
| <a name="input_message_retention_seconds"></a> [message\_retention\_seconds](#input\_message\_retention\_seconds) | How long SQS retains messages in seconds | `number` | `345600` | no |
| <a name="input_name"></a> [name](#input\_name) | A descriptive name for the SQS queue. FIFO queues must end with .fifo | `string` | n/a | yes |
| <a name="input_policy"></a> [policy](#input\_policy) | Queue policy JSON. Set to empty string to skip queue policy creation, or 'default' to use the module default policy | `string` | `""` | no |
| <a name="input_receive_wait_time_seconds"></a> [receive\_wait\_time\_seconds](#input\_receive\_wait\_time\_seconds) | Long polling wait time in seconds | `number` | `0` | no |
| <a name="input_redrive_arn"></a> [redrive\_arn](#input\_redrive\_arn) | Dead-letter queue ARN used for redrive policy | `string` | `""` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to be applied to resources | `map(string)` | n/a | yes |
| <a name="input_visibility_timeout_seconds"></a> [visibility\_timeout\_seconds](#input\_visibility\_timeout\_seconds) | Visibility timeout for the queue in seconds | `number` | `30` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_kms_key"></a> [kms\_key](#output\_kms\_key) | The KMS key generated for the queue when kms\_alias is set |
| <a name="output_kms_key_arn"></a> [kms\_key\_arn](#output\_kms\_key\_arn) | KMS key ARN when encryption is enabled |
| <a name="output_queue_arn"></a> [queue\_arn](#output\_queue\_arn) | ARN of the created queue |
| <a name="output_queue_id"></a> [queue\_id](#output\_queue\_id) | ID of the created queue |
| <a name="output_queue_name"></a> [queue\_name](#output\_queue\_name) | Name of the created queue |
| <a name="output_queue_url"></a> [queue\_url](#output\_queue\_url) | URL of the created queue |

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
