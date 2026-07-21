terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# azurerm v4 makes subscription_id mandatory in the provider block.
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Minimal invocation: a monitoring resource group plus the two shared Action
# Groups, created with no webhook receivers (datadog_webhook_uri omitted). Wire
# the Datadog webhook in later, or leave the groups for downstream monitors.
module "rhythmic_core" {
  source = "../../"

  location = var.location

  tags = {
    managed_by = "terraform"
    module     = "terraform-azurerm-rhythmic-core"
  }
}
