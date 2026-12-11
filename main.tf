# Keeps new Google Cloud resources, and Cloud Logging's default storage, in the UK.

locals {
  parent_type = split("/", var.parent)[0]
  parent_id   = split("/", var.parent)[1]
  locations   = concat(var.allowed_locations, var.allow_global ? ["global"] : [])
}

# gcp.resourceLocations: where new resources of supported services may be created.
resource "google_org_policy_policy" "resource_locations" {
  name   = "${var.parent}/policies/gcp.resourceLocations"
  parent = var.parent

  # Enforced policy (skipped in dry-run mode).
  dynamic "spec" {
    for_each = var.dry_run ? [] : [1]
    content {
      rules {
        values {
          allowed_values = local.locations
        }
      }
    }
  }

  # Dry run: violations are logged to Cloud Audit Logs, nothing is blocked.
  dynamic "dry_run_spec" {
    for_each = var.dry_run ? [1] : []
    content {
      rules {
        values {
          allowed_values = local.locations
        }
      }
    }
  }
}

# Cloud Logging stores the _Default and _Required log buckets of new projects in "global" unless told otherwise.
resource "google_logging_organization_settings" "uk" {
  count            = var.set_logging_location && local.parent_type == "organizations" ? 1 : 0
  organization     = local.parent_id
  storage_location = var.logging_location
}

resource "google_logging_folder_settings" "uk" {
  count            = var.set_logging_location && local.parent_type == "folders" ? 1 : 0
  folder           = local.parent_id
  storage_location = var.logging_location
}
