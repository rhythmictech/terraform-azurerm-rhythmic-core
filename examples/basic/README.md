# basic

Minimal invocation of `terraform-azurerm-rhythmic-core`: a monitoring resource
group plus the two shared Action Groups (`rhythmic-accountalerts` /
`rhythmic-costalerts`), created with no webhook receivers.

Set `datadog_webhook_uri` on the module call to attach a Datadog webhook to both
Action Groups.

```bash
terraform init
terraform plan -var 'subscription_id=00000000-0000-0000-0000-000000000000'
```
