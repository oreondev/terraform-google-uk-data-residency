output "policy_name" {
  description = "Name of the organisation policy."
  value       = google_org_policy_policy.resource_locations.name
}

output "allowed_locations" {
  description = "Locations allowed by the policy."
  value       = local.locations
}

output "mode" {
  description = "dry_run (logging only) or enforced."
  value       = var.dry_run ? "dry_run" : "enforced"
}
