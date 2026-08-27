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
  description = "Datadog Azure webhook intake URI, wired DIRECTLY into both Action Groups' webhook receivers. CAUTION: a receiver's service_uri is returned by actionGroups/read, so any key embedded in it is readable by every subscription Reader; prefer datadog_webhook_api_key, which keeps the key out of Azure-readable configuration via the built-in relay. Mutually exclusive with datadog_webhook_api_key. Leave both null to create receiver-less Action Groups (wire up later)."
  type        = string
  default     = null
  sensitive   = true
}

variable "datadog_webhook_api_key" {
  description = "Datadog API key for Action Group alert delivery. When set, the module creates a small Logic App relay that both Action Groups POST to; the relay adds this key as a DD-API-KEY header server-side, so the key never appears in the Reader-visible Action Group service_uri or in Azure-readable workflow configuration. Use a DEDICATED key: Datadog API keys cannot be scoped, so an independently revocable per-surface key is the only blast-radius control. Mutually exclusive with datadog_webhook_uri."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.datadog_webhook_api_key == null || var.datadog_webhook_uri == null
    error_message = "Set at most one of datadog_webhook_api_key (built-in relay, preferred) and datadog_webhook_uri (direct receiver URI)."
  }
}

variable "datadog_site" {
  description = "Datadog site domain the relay posts alerts to (datadoghq.com for US1, datadoghq.eu for EU1, us3.datadoghq.com, ...). Only used when datadog_webhook_api_key is set."
  type        = string
  default     = "datadoghq.com"
}

variable "relay_logic_app_name" {
  description = "Name of the Logic App relay workflow. Only created when datadog_webhook_api_key is set."
  type        = string
  default     = "rhythmic-datadog-relay"
}

variable "tags" {
  description = "User-defined tags merged onto all resources."
  type        = map(string)
  default     = {}
}
