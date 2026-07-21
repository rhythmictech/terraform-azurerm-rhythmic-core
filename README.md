# terraform-azurerm-rhythmic-core

Baseline Azure monitoring scaffolding for a Rhythmic-managed subscription. The
module creates, per invocation:

- an `azurerm_resource_group` (default name `rhythmic-monitoring`) that owns the
  shared monitoring resources, and
- two shared `azurerm_monitor_action_group` resources:
  - **`rhythmic-accountalerts`** — the destination for account / security /
    health alerts, and
  - **`rhythmic-costalerts`** — the destination for budget / cost alerts.

Each Action Group optionally POSTs to Datadog via a `webhook_receiver` (enabled
by setting `datadog_webhook_uri`) using Azure's common alert schema. The Action
Group resource IDs are exported so downstream monitor modules can attach alerts
to them.

Call the module once per subscription. It requires only the `azurerm` provider.

## Usage

```hcl
module "rhythmic_core" {
  source  = "rhythmictech/rhythmic-core/azurerm"
  version = "~> 0.1"

  location = "eastus"

  # Optional: attach a Datadog webhook receiver to both Action Groups.
  # Omit (or set to null) to create receiver-less Action Groups to wire up later.
  # datadog_webhook_uri = "https://app.datadoghq.com/intake/webhook/azure?key=..."

  tags = {
    managed_by = "terraform"
  }
}
```

See [`examples/basic`](examples/basic) for a runnable configuration.

## Notes

- **Action Group `short_name` is capped at 12 characters** by Azure. The
  `account_action_group_short_name` and `cost_action_group_short_name` variables
  validate this limit at plan time.
- Action Groups are region-agnostic ("Global"); only the resource group takes a
  `location`.
- `datadog_webhook_uri` is marked sensitive. When it is null the webhook
  receiver block collapses to zero receivers, so the Action Groups are still
  created and can be wired to Datadog later without recreating them.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.81.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_tags"></a> [tags](#module\_tags) | rhythmictech/tags/terraform | ~> 1.1 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_monitor_action_group.account](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_action_group) | resource |
| [azurerm_monitor_action_group.cost](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_action_group) | resource |
| [azurerm_resource_group.monitoring](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account_action_group_name"></a> [account\_action\_group\_name](#input\_account\_action\_group\_name) | Name of the account-alerts Action Group. | `string` | `"rhythmic-accountalerts"` | no |
| <a name="input_account_action_group_short_name"></a> [account\_action\_group\_short\_name](#input\_account\_action\_group\_short\_name) | Short name (<=12 chars) for the account-alerts Action Group; shown in notifications. | `string` | `"rhythacct"` | no |
| <a name="input_cost_action_group_name"></a> [cost\_action\_group\_name](#input\_cost\_action\_group\_name) | Name of the cost-alerts Action Group. | `string` | `"rhythmic-costalerts"` | no |
| <a name="input_cost_action_group_short_name"></a> [cost\_action\_group\_short\_name](#input\_cost\_action\_group\_short\_name) | Short name (<=12 chars) for the cost-alerts Action Group; shown in notifications. | `string` | `"rhythcost"` | no |
| <a name="input_datadog_webhook_uri"></a> [datadog\_webhook\_uri](#input\_datadog\_webhook\_uri) | Datadog Azure webhook intake URI. When set, both Action Groups POST alerts to Datadog via a webhook receiver. Leave null to create receiver-less Action Groups (wire up later). | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the monitoring resource group (e.g. eastus). | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the monitoring resource group this module creates. | `string` | `"rhythmic-monitoring"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | User-defined tags merged onto all resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_account_action_group_id"></a> [account\_action\_group\_id](#output\_account\_action\_group\_id) | Resource ID of the account-alerts Action Group (attach account/security monitors here). |
| <a name="output_account_action_group_name"></a> [account\_action\_group\_name](#output\_account\_action\_group\_name) | Name of the account-alerts Action Group. |
| <a name="output_cost_action_group_id"></a> [cost\_action\_group\_id](#output\_cost\_action\_group\_id) | Resource ID of the cost-alerts Action Group (attach budget/cost monitors here). |
| <a name="output_cost_action_group_name"></a> [cost\_action\_group\_name](#output\_cost\_action\_group\_name) | Name of the cost-alerts Action Group. |
| <a name="output_resource_group_id"></a> [resource\_group\_id](#output\_resource\_group\_id) | Resource ID of the monitoring resource group. |
| <a name="output_resource_group_location"></a> [resource\_group\_location](#output\_resource\_group\_location) | Azure region of the monitoring resource group. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Name of the monitoring resource group. |
<!-- END_TF_DOCS -->
