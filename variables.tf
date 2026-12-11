variable "parent" {
  description = "Where the policy applies: organizations/123456789012, folders/123456789012 or projects/my-project."
  type        = string
  validation {
    condition     = can(regex("^(organizations|folders|projects)/[a-z0-9-]+$", var.parent))
    error_message = "parent must be organizations/ID, folders/ID or projects/ID."
  }
}

variable "allowed_locations" {
  description = "Allowed locations. in:gb-locations is Google's United Kingdom value group (London, europe-west2, and its zones)."
  type        = list(string)
  default     = ["in:gb-locations"]
}

variable "allow_global" {
  description = "Also allow the global location. Some services need it (Secret Manager automatic replication, Managed Microsoft AD); data in global can be stored anywhere."
  type        = bool
  default     = false
}

variable "dry_run" {
  description = "Log violations without blocking anything. Start here, read the audit logs for a week, then set false."
  type        = bool
  default     = true
}

variable "set_logging_location" {
  description = "Set Cloud Logging's default storage location for new projects under an organisation or folder parent."
  type        = bool
  default     = true
}

variable "logging_location" {
  description = "Cloud Logging default storage location."
  type        = string
  default     = "europe-west2"
}
