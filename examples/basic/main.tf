module "uk_data_residency" {
  source = "../.."

  parent  = "folders/123456789012" # a test folder first, then the organisation
  dry_run = true                   # read the audit logs, then set false
}
