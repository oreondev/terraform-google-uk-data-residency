mock_provider "google" {}

run "folder_dry_run_by_default" {
  command = plan
  variables { parent = "folders/123456789012" }

  assert {
    condition     = length(google_org_policy_policy.resource_locations.spec) == 0 && length(google_org_policy_policy.resource_locations.dry_run_spec) == 1
    error_message = "Dry run by default: only dry_run_spec set"
  }
  assert {
    condition     = google_org_policy_policy.resource_locations.dry_run_spec[0].rules[0].values[0].allowed_values == tolist(["in:gb-locations"])
    error_message = "Default location is the UK value group"
  }
  assert {
    condition     = length(google_logging_folder_settings.uk) == 1 && length(google_logging_organization_settings.uk) == 0
    error_message = "Folder parent sets folder logging settings"
  }
}

run "enforced_on_organisation_with_global" {
  command = plan
  variables {
    parent       = "organizations/123456789012"
    dry_run      = false
    allow_global = true
  }
  assert {
    condition     = length(google_org_policy_policy.resource_locations.spec) == 1 && contains(google_org_policy_policy.resource_locations.spec[0].rules[0].values[0].allowed_values, "global")
    error_message = "Enforced spec with global allowed"
  }
  assert {
    condition     = google_logging_organization_settings.uk[0].storage_location == "europe-west2"
    error_message = "Organisation logging location set to London"
  }
}

run "project_parent_has_no_logging_settings" {
  command = plan
  variables { parent = "projects/my-project" }
  assert {
    condition     = length(google_logging_folder_settings.uk) + length(google_logging_organization_settings.uk) == 0
    error_message = "Logging settings exist only for organisations and folders"
  }
}

run "bad_parent_is_refused" {
  command = plan
  variables { parent = "my-project" }
  expect_failures = [var.parent]
}
