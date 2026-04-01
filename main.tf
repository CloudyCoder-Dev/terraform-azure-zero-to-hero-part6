data "azurerm_virtual_machine" "vm" {
  name                = var.vm_name
  resource_group_name = var.resource_group_name
}

data "azurerm_managed_disk" "os_disk" {
  name                = var.os_disk_name
  resource_group_name = var.resource_group_name
}

data "azurerm_resource_group" "snapshot_rg" {
  name = var.snapshot_resource_group_name
}

resource "azurerm_data_protection_backup_vault" "vault" {
  name                = var.backup_vault_name
  resource_group_name = var.resource_group_name
  location            = var.location
  datastore_type      = "VaultStore"
  redundancy          = "LocallyRedundant"

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_role_assignment" "vault_disk_reader" {
  scope                = data.azurerm_managed_disk.os_disk.id
  role_definition_name = "Disk Backup Reader"
  principal_id         = azurerm_data_protection_backup_vault.vault.identity[0].principal_id
}

resource "azurerm_role_assignment" "vault_snapshot_contributor" {
  scope                = data.azurerm_resource_group.snapshot_rg.id
  role_definition_name = "Disk Snapshot Contributor"
  principal_id         = azurerm_data_protection_backup_vault.vault.identity[0].principal_id
}

module "backup_policy" {
  source = "./modules/backup_policy"

  backup_policy_name = var.backup_policy_name
  vault_id           = azurerm_data_protection_backup_vault.vault.id
}

module "vm_backup" {
  source = "./modules/vm_backup"

  name                         = "${var.vm_name}-osdisk-backup"
  location                     = var.location
  vault_id                     = azurerm_data_protection_backup_vault.vault.id
  disk_id                      = data.azurerm_managed_disk.os_disk.id
  backup_policy_id             = module.backup_policy.backup_policy_id
  snapshot_resource_group_name = var.snapshot_resource_group_name

  depends_on = [
    azurerm_role_assignment.vault_disk_reader,
    azurerm_role_assignment.vault_snapshot_contributor
  ]
}