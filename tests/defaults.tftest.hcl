mock_provider "azurerm" {
  source = "./tests/setup"
}

# Default happy path with a Datadog webhook URI supplied: the monitoring RG uses
# its default name, both Action Groups are planned, and each renders exactly one
# webhook_receiver pointing at the given service_uri with the common alert schema.
run "defaults_with_webhook" {
  command = plan

  variables {
    location            = "eastus"
    datadog_webhook_uri = "https://app.datadoghq.com/intake/webhook/azure?key=example"
  }

  assert {
    condition     = azurerm_resource_group.monitoring.name == "rhythmic-monitoring"
    error_message = "resource group should default to rhythmic-monitoring"
  }

  assert {
    condition     = azurerm_resource_group.monitoring.location == "eastus"
    error_message = "resource group location should be the supplied var.location"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.name == "rhythmic-accountalerts"
    error_message = "account action group name should be rhythmic-accountalerts"
  }

  assert {
    condition     = azurerm_monitor_action_group.cost.name == "rhythmic-costalerts"
    error_message = "cost action group name should be rhythmic-costalerts"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.resource_group_name == "rhythmic-monitoring"
    error_message = "account action group should live in the monitoring resource group"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.account.webhook_receiver) == 1
    error_message = "account action group should render exactly one webhook_receiver when the uri is set"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.cost.webhook_receiver) == 1
    error_message = "cost action group should render exactly one webhook_receiver when the uri is set"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.webhook_receiver[0].service_uri == "https://app.datadoghq.com/intake/webhook/azure?key=example"
    error_message = "account webhook_receiver should use the supplied datadog_webhook_uri"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.webhook_receiver[0].use_common_alert_schema == true
    error_message = "account webhook_receiver should enable the common alert schema"
  }

  assert {
    condition     = azurerm_monitor_action_group.cost.webhook_receiver[0].use_common_alert_schema == true
    error_message = "cost webhook_receiver should enable the common alert schema"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.short_name == "rhythacct"
    error_message = "account action group should use the default short_name"
  }

  assert {
    condition     = azurerm_monitor_action_group.cost.short_name == "rhythcost"
    error_message = "cost action group should use the default short_name"
  }
}
