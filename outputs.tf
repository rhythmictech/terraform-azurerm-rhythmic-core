output "resource_group_name" {
  description = "Name of the monitoring resource group."
  value       = azurerm_resource_group.monitoring.name
}

output "resource_group_id" {
  description = "Resource ID of the monitoring resource group."
  value       = azurerm_resource_group.monitoring.id
}

output "resource_group_location" {
  description = "Azure region of the monitoring resource group."
  value       = azurerm_resource_group.monitoring.location
}

output "account_action_group_id" {
  description = "Resource ID of the account-alerts Action Group (attach account/security monitors here)."
  value       = azurerm_monitor_action_group.account.id
}

output "account_action_group_name" {
  description = "Name of the account-alerts Action Group."
  value       = azurerm_monitor_action_group.account.name
}

output "cost_action_group_id" {
  description = "Resource ID of the cost-alerts Action Group (attach budget/cost monitors here)."
  value       = azurerm_monitor_action_group.cost.id
}

output "cost_action_group_name" {
  description = "Name of the cost-alerts Action Group."
  value       = azurerm_monitor_action_group.cost.name
}

output "relay_logic_app_id" {
  description = "Resource ID of the Datadog relay Logic App, or null when the relay is not enabled."
  value       = local.relay_enabled ? azurerm_logic_app_workflow.datadog[0].id : null
}

output "relay_logic_app_name" {
  description = "Name of the Datadog relay Logic App, or null when the relay is not enabled."
  value       = local.relay_enabled ? azurerm_logic_app_workflow.datadog[0].name : null
}
