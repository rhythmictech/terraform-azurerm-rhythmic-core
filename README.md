# terraform-azurerm-rhythmic-core

Baseline Azure monitoring scaffolding for a Rhythmic-managed subscription. The
module creates, per invocation:

- an `azurerm_resource_group` (default name `rhythmic-monitoring`) that owns the
  shared monitoring resources, and
- two shared `azurerm_monitor_action_group` resources:
  - **`rhythmic-accountalerts`** — the destination for account / security /
    health alerts, and
  - **`rhythmic-costalerts`** — the destination for budget / cost alerts.

Each Action Group optionally delivers to Datadog, using Azure's common alert
schema, through one of two mutually exclusive paths:

- **`datadog_webhook_api_key` (preferred):** the module builds a small
  Consumption Logic App relay that both Action Groups POST to; the relay adds
  the key as a `DD-API-KEY` header server-side. The key is held as a
  `SecureString` workflow parameter and the forwarding action secures its
  inputs, so the key appears in neither Azure-readable configuration nor the
  workflow run history.
- **`datadog_webhook_uri` (escape hatch):** the URI is wired directly into the
  webhook receivers. Anything embedded in it (including an API key, which is
  the only authentication Datadog's webhook intake supports without headers)
  is returned by `actionGroups/read` and therefore readable by every
  subscription **Reader**.

The Action Group resource IDs are exported so downstream monitor modules can
attach alerts to them.

Call the module once per subscription. It requires only the `azurerm` provider.

## Usage

```hcl
module "rhythmic_core" {
  source  = "rhythmictech/rhythmic-core/azurerm"
  version = "~> 0.2"

  location = "eastus"

  # Preferred: deliver Action Group alerts to Datadog through the built-in
  # Logic App relay. Use a DEDICATED, independently revocable API key: Datadog
  # API keys cannot be scoped, so per-surface keys are the only blast-radius
  # control. Omit to create receiver-less Action Groups to wire up later.
  datadog_webhook_api_key = var.datadog_webhook_api_key
  # datadog_site          = "datadoghq.com" # US1 (default)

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
- Both delivery inputs are marked sensitive. When neither is set the webhook
  receiver block collapses to zero receivers, so the Action Groups are still
  created and can be wired to Datadog later without recreating them.
- **Relay residual risk:** a subscription Reader can read the Logic App
  callback URL (a SAS) and invoke the relay, injecting alert-shaped events into
  the Datadog org. That is event injection without key theft; regenerate the
  SAS by replacing the workflow if it is ever exposed more widely.
- **Rotating the relay key:** SecureString parameter values are never returned
  by the API, so the workflow ignores parameter drift. After changing
  `datadog_webhook_api_key`, force it in with
  `terraform apply -replace=module.<name>.azurerm_logic_app_workflow.datadog[0]`
  (this also regenerates the trigger SAS and re-points both Action Groups in
  the same apply).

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
| [azurerm_logic_app_action_custom.datadog](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/logic_app_action_custom) | resource |
| [azurerm_logic_app_trigger_http_request.datadog](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/logic_app_trigger_http_request) | resource |
| [azurerm_logic_app_workflow.datadog](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/logic_app_workflow) | resource |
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
| <a name="input_datadog_site"></a> [datadog\_site](#input\_datadog\_site) | Datadog site domain the relay posts alerts to (datadoghq.com for US1, datadoghq.eu for EU1, us3.datadoghq.com, ...). Only used when datadog\_webhook\_api\_key is set. | `string` | `"datadoghq.com"` | no |
| <a name="input_datadog_webhook_api_key"></a> [datadog\_webhook\_api\_key](#input\_datadog\_webhook\_api\_key) | Datadog API key for Action Group alert delivery. When set, the module creates a small Logic App relay that both Action Groups POST to; the relay adds this key as a DD-API-KEY header server-side, so the key never appears in the Reader-visible Action Group service\_uri or in Azure-readable workflow configuration. Use a DEDICATED key: Datadog API keys cannot be scoped, so an independently revocable per-surface key is the only blast-radius control. Mutually exclusive with datadog\_webhook\_uri. | `string` | `null` | no |
| <a name="input_datadog_webhook_uri"></a> [datadog\_webhook\_uri](#input\_datadog\_webhook\_uri) | Datadog Azure webhook intake URI, wired DIRECTLY into both Action Groups' webhook receivers. CAUTION: a receiver's service\_uri is returned by actionGroups/read, so any key embedded in it is readable by every subscription Reader; prefer datadog\_webhook\_api\_key, which keeps the key out of Azure-readable configuration via the built-in relay. Mutually exclusive with datadog\_webhook\_api\_key. Leave both null to create receiver-less Action Groups (wire up later). | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the monitoring resource group (e.g. eastus). | `string` | n/a | yes |
| <a name="input_relay_logic_app_name"></a> [relay\_logic\_app\_name](#input\_relay\_logic\_app\_name) | Name of the Logic App relay workflow. Only created when datadog\_webhook\_api\_key is set. | `string` | `"rhythmic-datadog-relay"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the monitoring resource group this module creates. | `string` | `"rhythmic-monitoring"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | User-defined tags merged onto all resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_account_action_group_id"></a> [account\_action\_group\_id](#output\_account\_action\_group\_id) | Resource ID of the account-alerts Action Group (attach account/security monitors here). |
| <a name="output_account_action_group_name"></a> [account\_action\_group\_name](#output\_account\_action\_group\_name) | Name of the account-alerts Action Group. |
| <a name="output_cost_action_group_id"></a> [cost\_action\_group\_id](#output\_cost\_action\_group\_id) | Resource ID of the cost-alerts Action Group (attach budget/cost monitors here). |
| <a name="output_cost_action_group_name"></a> [cost\_action\_group\_name](#output\_cost\_action\_group\_name) | Name of the cost-alerts Action Group. |
| <a name="output_relay_logic_app_id"></a> [relay\_logic\_app\_id](#output\_relay\_logic\_app\_id) | Resource ID of the Datadog relay Logic App, or null when the relay is not enabled. |
| <a name="output_relay_logic_app_name"></a> [relay\_logic\_app\_name](#output\_relay\_logic\_app\_name) | Name of the Datadog relay Logic App, or null when the relay is not enabled. |
| <a name="output_resource_group_id"></a> [resource\_group\_id](#output\_resource\_group\_id) | Resource ID of the monitoring resource group. |
| <a name="output_resource_group_location"></a> [resource\_group\_location](#output\_resource\_group\_location) | Azure region of the monitoring resource group. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Name of the monitoring resource group. |
<!-- END_TF_DOCS -->
