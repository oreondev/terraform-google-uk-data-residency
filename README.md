# terraform-google-uk-data-residency

Keep new Google Cloud resources in the UK: the `gcp.resourceLocations` organisation policy set to Google's United Kingdom value group (`in:gb-locations`, which is London, europe-west2), with a dry-run mode to try it safely, and Cloud Logging's default storage location set to London for new projects.

## What it sets

| Piece | Effect |
|---|---|
| `gcp.resourceLocations` on an organisation, folder or project | New resources of the supported services can only be created in the allowed locations |
| Dry run (default) | The same policy as `dry_run_spec`: violations are written to Cloud Audit Logs, nothing is blocked |
| Cloud Logging settings (organisation or folder parent) | Log buckets of new projects are created in europe-west2 instead of the default location |

## Registries

- Terraform Registry: [oreondev/uk-data-residency/google](https://registry.terraform.io/modules/oreondev/uk-data-residency/google)
- OpenTofu Registry: [oreondev/uk-data-residency/google](https://search.opentofu.org/module/oreondev/uk-data-residency/google)

## Usage

```hcl
module "uk_data_residency" {
  source  = "oreondev/uk-data-residency/google"
  version = "~> 0.1"

  parent  = "folders/123456789012" # or organizations/ID, or projects/ID
  dry_run = true                   # watch the audit logs for a week, then set false
}
```

The caller needs the Organization Policy Administrator role (`roles/orgpolicy.policyAdmin`) on the parent, and Logging admin rights on it for the logging settings.

Roll-out: dry run on a test folder, look for policy violations in the audit logs during normal deploys, decide whether anything needs `allow_global = true`, then enforce, then move up to the organisation.

## Limits, from Google's documentation

- The policy applies **only to newly created resources**. Existing resources elsewhere stay where they are.
- It covers **a list of supported services**, not all of them. Global resources (VPC networks, instance templates, Cloud Asset feeds, Certificate Manager maps) are not restricted; subnets and the disks inside templates are.
- Some services need the `global` location: Secret Manager with automatic replication (use user-managed replication to europe-west2 instead) and Managed Microsoft AD. Allowing `global` lets data be stored anywhere for those services.
- Google says these policies "aren't data storage commitments": some services may process data elsewhere. Check the per-service notes in [Google's list of supported services](https://cloud.google.com/resource-manager/docs/organization-policy/defining-locations-supported-services) for the products you use.
- Cloud SQL and AlloyDB automated backups are exempt from the policy.

A policy is evidence of a technical control, not a legal opinion on UK GDPR.

## Tests

`terraform test` runs offline with a mocked provider: dry run versus enforced, the UK value group, `global`, logging settings per parent type, and parent validation.

## Related

- [terraform-aws-uk-data-residency](https://github.com/oreondev/terraform-aws-uk-data-residency): the same for AWS, with a rule for Bedrock cross-Region inference.
- [terraform-google-project-baseline](https://github.com/oreondev/terraform-google-project-baseline): a secure starting point for new projects.
- [London cloud region price index](https://www.oreonit.com/london-cloud-region-price-index-aws-azure-google-cloud/).
- Built by [Oreon IT](https://www.oreonit.com), a Google Cloud partner and DevOps consultancy in London. For a full set-up, see our fixed-price [Google Cloud landing zone setup](https://www.oreonit.com/landing-zone-setup-for-google-cloud/).

## Licence

MIT. See [LICENSE](LICENSE).
