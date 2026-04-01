resource "azurerm_data_protection_backup_policy_disk" "this" {
  name     = var.backup_policy_name
  vault_id = var.vault_id

  backup_repeating_time_intervals = [
    "R/2026-03-30T23:00:00+00:00/P1D"
  ]

  default_retention_duration = "P7D"
}