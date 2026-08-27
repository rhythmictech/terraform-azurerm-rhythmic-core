locals {
  # Applied to every resource. module.tags.tags_no_name yields the standardized
  # Rhythmic tag set (team, service, terraform_managed, terraform_workspace)
  # merged with user var.tags, excluding the Name key (mirrors the AWS core).
  tags = module.tags.tags_no_name

  # Whether the built-in Logic App relay is created (see relay.tf). The input
  # is sensitive; its presence/absence is not, so strip the sensitivity for use
  # in count.
  relay_enabled = nonsensitive(var.datadog_webhook_api_key != null)

  # Whether to attach the Datadog webhook receiver. datadog_webhook_uri is
  # sensitive, so a for_each derived from it would be sensitive too (and cannot
  # be iterated). Only the presence/absence of a delivery path drives the block
  # count, which is not itself a secret, so strip the sensitivity here.
  webhook_receivers = (nonsensitive(var.datadog_webhook_uri != null) || local.relay_enabled) ? ["datadog"] : []

  # What the Action Groups actually POST to: the relay's trigger URL when the
  # relay is enabled, otherwise the caller-supplied direct URI. Evaluated even
  # when webhook_receivers is empty, in which case the value is null and unused.
  webhook_service_uri = local.relay_enabled ? azurerm_logic_app_trigger_http_request.datadog[0].callback_url : var.datadog_webhook_uri
}
