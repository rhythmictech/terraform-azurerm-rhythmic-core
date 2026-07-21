mock_provider "azurerm" {
  source = "./tests/setup"
}

# A 13-character account short_name exceeds the Azure Action Group 12-char limit
# and must trip the variable validation.
run "account_short_name_too_long" {
  command = plan

  variables {
    location                        = "eastus"
    account_action_group_short_name = "thirteenchars"
  }

  expect_failures = [
    var.account_action_group_short_name,
  ]
}

# Same 12-char limit on the cost short_name.
run "cost_short_name_too_long" {
  command = plan

  variables {
    location                     = "eastus"
    cost_action_group_short_name = "thirteenchars"
  }

  expect_failures = [
    var.cost_action_group_short_name,
  ]
}

# A 12-character short_name is exactly at the limit and must pass validation.
run "short_name_at_limit_ok" {
  command = plan

  variables {
    location                        = "eastus"
    account_action_group_short_name = "twelvecharss"
    cost_action_group_short_name    = "twelvecharss"
  }

  assert {
    condition     = azurerm_monitor_action_group.account.short_name == "twelvecharss"
    error_message = "a 12-character short_name should be accepted"
  }
}
