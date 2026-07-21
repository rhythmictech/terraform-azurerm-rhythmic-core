variable "resource_group_name" {
  description = "Name of the monitoring resource group this module creates."
  type        = string
  default     = "rhythmic-monitoring"
}

variable "location" {
  description = "Azure region for the monitoring resource group (e.g. eastus)."
  type        = string
}

variable "account_action_group_name" {
  description = "Name of the account-alerts Action Group."
  type        = string
  default     = "rhythmic-accountalerts"
}

variable "cost_action_group_name" {
  description = "Name of the cost-alerts Action Group."
  type        = string
  default     = "rhythmic-costalerts"
}

variable "account_action_group_short_name" {
  description = "Short name (<=12 chars) for the account-alerts Action Group; shown in notifications."
  type        = string
  default     = "rhythacct"

  validation {
    condition     = length(var.account_action_group_short_name) <= 12
    error_message = "Azure Action Group short_name must be 12 characters or fewer."
  }
}

variable "cost_action_group_short_name" {
  description = "Short name (<=12 chars) for the cost-alerts Action Group; shown in notifications."
  type        = string
  default     = "rhythcost"

  validation {
    condition     = length(var.cost_action_group_short_name) <= 12
    error_message = "Azure Action Group short_name must be 12 characters or fewer."
  }
}

variable "datadog_webhook_uri" {
  description = "Datadog Azure webhook intake URI. When set, both Action Groups POST alerts to Datadog via a webhook receiver. Leave null to create receiver-less Action Groups (wire up later)."
  type        = string
  default     = null
  sensitive   = true
}

variable "tags" {
  description = "User-defined tags merged onto all resources."
  type        = map(string)
  default     = {}
}
