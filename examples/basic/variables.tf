variable "subscription_id" {
  description = "Azure subscription id the monitoring baseline is deployed into."
  type        = string
}

variable "location" {
  description = "Azure region for the monitoring resource group."
  type        = string
  default     = "eastus"
}
