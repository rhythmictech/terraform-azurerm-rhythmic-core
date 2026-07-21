mock_provider "azurerm" {
  source = "./tests/setup"
}

# When datadog_webhook_uri is left null the dynamic block collapses: both Action
# Groups are still created, but with zero webhook receivers (wired up later).
run "no_webhook_zero_receivers" {
  command = plan

  variables {
    location            = "eastus"
    datadog_webhook_uri = null
  }

  assert {
    condition     = length(azurerm_monitor_action_group.account.webhook_receiver) == 0
    error_message = "account action group should have zero webhook receivers when the uri is null"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.cost.webhook_receiver) == 0
    error_message = "cost action group should have zero webhook receivers when the uri is null"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.name == "rhythmic-accountalerts"
    error_message = "account action group is still created without a webhook"
  }

  assert {
    condition     = azurerm_monitor_action_group.cost.name == "rhythmic-costalerts"
    error_message = "cost action group is still created without a webhook"
  }
}

# datadog_webhook_uri defaults to null, so omitting it entirely behaves the same.
run "webhook_omitted_defaults_null" {
  command = plan

  variables {
    location = "eastus"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.account.webhook_receiver) == 0
    error_message = "omitting datadog_webhook_uri should default to no receivers"
  }
}
