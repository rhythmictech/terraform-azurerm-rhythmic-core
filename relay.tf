########################################
# Action Group -> Datadog relay (Consumption Logic App), created only when
# datadog_webhook_api_key is set.
#
# WHY A RELAY EXISTS AT ALL: an Action Group webhook receiver's service_uri is
# returned in full by `Microsoft.Insights/actionGroups/read`, which plain
# subscription Reader includes. Datadog's webhook intake authenticates with the
# API key as a query parameter (Azure webhooks cannot send custom headers), so
# the simple wiring hands an org-wide intake key to every Reader on the
# subscription. Datadog API keys cannot be scoped -- scopes exist only for
# application keys -- so the key cannot be defanged; it has to be hidden. This
# relay is the hide-the-key alternative Datadog's own documentation suggests:
# the Action Groups POST to a Logic App, and the Logic App adds the key as a
# DD-API-KEY header server-side.
#
# WHERE THE KEY LIVES, and the two traps this file steps around:
#   1. It is a SecureString workflow parameter: ARM reads of the workflow do
#      not return secured parameter values.
#   2. The forwarding action sets runtimeConfiguration.secureData on its
#      INPUTS. Without that, the resolved DD-API-KEY header is recorded in the
#      run history, and run history is readable with */read (subscription
#      Reader) -- the same leak through a side door. Outputs stay unsecured on
#      purpose so Datadog's response remains visible for debugging; the
#      response never contains the key.
#
# RESIDUAL, accepted: a Reader can read the Logic App callback URL (a SAS) and
# therefore INVOKE the relay, injecting alert-shaped events into the Datadog
# org. That is event injection without key theft: revocable by regenerating
# the SAS (replace the workflow), and a step down from the direct wiring,
# where the same Reader could lift the key itself and send any telemetry from
# anywhere until the key is rotated.
#
# ROTATION: the workflow ignores parameter changes because the API never
# returns secured values, so Terraform cannot diff them (leaving them
# unignored shows a phantom diff on every plan). After rotating the key, force
# the new value in with:
#   terraform apply -replace=module.<name>.azurerm_logic_app_workflow.datadog[0]
# Replacing the workflow regenerates the trigger SAS too, which re-points both
# Action Groups on the same apply.
#
# COST: Consumption tier, per-execution billing; effectively zero at Action
# Group alert volume.
########################################

resource "azurerm_logic_app_workflow" "datadog" {
  count = local.relay_enabled ? 1 : 0

  name                = var.relay_logic_app_name
  location            = azurerm_resource_group.monitoring.location
  resource_group_name = azurerm_resource_group.monitoring.name

  workflow_parameters = {
    dd_api_key = jsonencode({
      type = "SecureString"
    })
  }

  parameters = {
    dd_api_key = var.datadog_webhook_api_key
  }

  lifecycle {
    # SecureString parameter values are never returned by the API; without
    # this, every plan shows a phantom parameter diff. See ROTATION above.
    ignore_changes = [parameters]
  }

  tags = local.tags
}

# The Action Groups POST the Common Alert Schema payload here; the callback URL
# (with its SAS) is what main.tf wires into both webhook receivers.
resource "azurerm_logic_app_trigger_http_request" "datadog" {
  count = local.relay_enabled ? 1 : 0

  name         = "action-group-alert"
  logic_app_id = azurerm_logic_app_workflow.datadog[0].id

  # Accept any JSON: schema enforcement here would make the relay the failure
  # point for alert-payload evolution, and Datadog's intake is the real
  # validator.
  schema = "{}"
}

# azurerm_logic_app_action_http exposes no runtimeConfiguration, and secureData
# is the load-bearing half of this design (trap 2 above), so the action is
# declared as a custom action carrying the full definition.
resource "azurerm_logic_app_action_custom" "datadog" {
  count = local.relay_enabled ? 1 : 0

  name         = "forward-to-datadog"
  logic_app_id = azurerm_logic_app_workflow.datadog[0].id

  body = jsonencode({
    type = "Http"
    inputs = {
      method = "POST"
      uri    = "https://event-management-intake.${var.datadog_site}/api/v2/events/webhook?integration_id=azure-monitor-alerts"
      headers = {
        "Content-Type" = "application/json"
        "DD-API-KEY"   = "@parameters('dd_api_key')"
      }
      body = "@triggerBody()"
    }
    runtimeConfiguration = {
      secureData = {
        properties = ["inputs"]
      }
    }
    runAfter = {}
  })
}
