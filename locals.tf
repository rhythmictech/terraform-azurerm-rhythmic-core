locals {
  # Applied to every resource. module.tags.tags_no_name yields the standardized
  # Rhythmic tag set (team, service, terraform_managed, terraform_workspace)
  # merged with user var.tags, excluding the Name key (mirrors the AWS core).
  tags = module.tags.tags_no_name

  # Whether to attach the Datadog webhook receiver. datadog_webhook_uri is
  # sensitive, so a for_each derived from it would be sensitive too (and cannot
  # be iterated). Only the presence/absence of the URI drives the block count,
  # which is not itself a secret, so strip the sensitivity here.
  webhook_receivers = nonsensitive(var.datadog_webhook_uri == null) ? [] : ["datadog"]
}
