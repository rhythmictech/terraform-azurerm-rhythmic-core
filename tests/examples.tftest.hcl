mock_provider "azurerm" {
  source = "./tests/setup"
}

# The examples/basic root config must produce a valid plan. It calls this module
# with the minimal input set (location only, no webhook), so this guards that the
# published example stays in sync with the module interface.
run "examples_basic_plans" {
  command = plan

  variables {
    subscription_id = "00000000-0000-0000-0000-000000000000"
    location        = "eastus"
  }

  module {
    source = "./examples/basic"
  }
}
