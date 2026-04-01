resource "azurerm_data_protection_backup_instance_disk" "this" {
  name                         = var.name
  location                     = var.location
  vault_id                     = var.vault_id
  disk_id                      = var.disk_id
  backup_policy_id             = var.backup_policy_id
  snapshot_resource_group_name = var.snapshot_resource_group_name
}