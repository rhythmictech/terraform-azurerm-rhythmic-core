# Standardized Rhythmic tag set (team/service + terraform metadata), merged with
# user var.tags. The tags module is pure string manipulation with no provider
# requirement of its own, so it keeps this module azurerm-only. enforce_case and
# names drive the module's Name output, which locals.tf drops via tags_no_name.
module "tags" {
  source  = "rhythmictech/tags/terraform"
  version = "~> 1.1"

  enforce_case = "UPPER"
  names        = ["Rhythmic-Monitoring"]

  tags = merge({
    team    = "Rhythmic"
    service = "azure_managed_services"
  }, var.tags)
}

# The monitoring resource group that owns the shared Action Groups. Created once
# per subscription the module is invoked against.
resource "azurerm_resource_group" "monitoring" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

# Account-alert Action Group: the destination account/security/health alerts
# route to. Its id is exported for downstream monitor modules to attach to.
resource "azurerm_monitor_action_group" "account" {
  name                = var.account_action_group_name
  resource_group_name = azurerm_resource_group.monitoring.name
  short_name          = var.account_action_group_short_name
  tags                = local.tags

  # Optional Datadog webhook: the dynamic block collapses to zero receivers when
  # neither datadog_webhook_api_key (built-in relay, preferred) nor
  # datadog_webhook_uri (direct URI) is set, so the Action Group can be wired
  # up later.
  dynamic "webhook_receiver" {
    for_each = local.webhook_receivers

    content {
      name                    = "datadog"
      service_uri             = local.webhook_service_uri
      use_common_alert_schema = true
    }
  }
}

# Cost-alert Action Group: the destination budget/cost alerts route to.
resource "azurerm_monitor_action_group" "cost" {
  name                = var.cost_action_group_name
  resource_group_name = azurerm_resource_group.monitoring.name
  short_name          = var.cost_action_group_short_name
  tags                = local.tags

  dynamic "webhook_receiver" {
    for_each = local.webhook_receivers

    content {
      name                    = "datadog"
      service_uri             = local.webhook_service_uri
      use_common_alert_schema = true
    }
  }
}
