mock_provider "azurerm" {
  source = "./tests/setup"
}

# datadog_webhook_api_key builds the Logic App relay and attaches a webhook
# receiver to both Action Groups. The receiver's service_uri is the relay's
# callback URL, which is computed at apply, so these assertions cover the
# things a plan can know: the relay resources exist and the forwarding action
# carries the two load-bearing details (the parameter-sourced DD-API-KEY
# header, and secureData on inputs -- without which the key is readable in run
# history).
run "relay_creates_workflow_and_receivers" {
  command = plan

  variables {
    location                = "eastus"
    datadog_webhook_api_key = "00000000000000000000000000000000"
  }

  assert {
    condition     = length(azurerm_logic_app_workflow.datadog) == 1
    error_message = "setting datadog_webhook_api_key should create the relay workflow"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.account.webhook_receiver) == 1
    error_message = "account action group should gain a webhook receiver via the relay"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.cost.webhook_receiver) == 1
    error_message = "cost action group should gain a webhook receiver via the relay"
  }

  assert {
    condition     = strcontains(azurerm_logic_app_action_custom.datadog[0].body, "@parameters('dd_api_key')")
    error_message = "the forwarding action must take the API key from the SecureString parameter, never inline"
  }

  assert {
    condition     = strcontains(azurerm_logic_app_action_custom.datadog[0].body, "secureData")
    error_message = "the forwarding action must secure its inputs, or the key is readable in run history"
  }

  assert {
    condition     = strcontains(azurerm_logic_app_action_custom.datadog[0].body, "event-management-intake.datadoghq.com")
    error_message = "the default Datadog site should be US1 (datadoghq.com)"
  }

  assert {
    condition     = jsondecode(azurerm_logic_app_workflow.datadog[0].workflow_parameters.dd_api_key).type == "SecureString"
    error_message = "the key parameter must be a SecureString, or ARM reads return its value"
  }
}

# datadog_site changes the intake host the relay posts to.
run "relay_respects_datadog_site" {
  command = plan

  variables {
    location                = "eastus"
    datadog_webhook_api_key = "00000000000000000000000000000000"
    datadog_site            = "datadoghq.eu"
  }

  assert {
    condition     = strcontains(azurerm_logic_app_action_custom.datadog[0].body, "event-management-intake.datadoghq.eu")
    error_message = "datadog_site should select the intake host"
  }
}

# The two delivery paths are mutually exclusive.
run "relay_and_direct_uri_conflict" {
  command = plan

  variables {
    location                = "eastus"
    datadog_webhook_api_key = "00000000000000000000000000000000"
    datadog_webhook_uri     = "https://example.invalid/webhook"
  }

  expect_failures = [
    var.datadog_webhook_api_key,
  ]
}

# DEFAULT PATH GUARD: with neither input set, no relay and no receivers.
run "relay_absent_by_default" {
  command = plan

  variables {
    location = "eastus"
  }

  assert {
    condition     = length(azurerm_logic_app_workflow.datadog) == 0
    error_message = "no relay should exist unless datadog_webhook_api_key is set"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.account.webhook_receiver) == 0
    error_message = "no receivers should exist when neither delivery input is set"
  }
}

# The pre-existing direct-URI path still works and does NOT build a relay.
run "direct_uri_path_unchanged" {
  command = plan

  variables {
    location            = "eastus"
    datadog_webhook_uri = "https://example.invalid/webhook"
  }

  assert {
    condition     = length(azurerm_logic_app_workflow.datadog) == 0
    error_message = "the direct-URI path must not create a relay"
  }

  assert {
    condition     = length(azurerm_monitor_action_group.account.webhook_receiver) == 1
    error_message = "the direct-URI path should still attach a receiver"
  }
}
