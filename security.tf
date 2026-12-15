data "azurerm_client_config" "current" {}

# 1. User-Assigned Managed Identity (passwordless authentication for workloads)
resource "azurerm_user_assigned_identity" "app" {
  name                = "id-devsecops-app-${random_string.suffix.result}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}

# 2. Hardened Azure Key Vault (RBAC + Soft Delete + Purge Protection)
resource "azurerm_key_vault" "lab" {
  name                       = "kv-secops-${random_string.suffix.result}"
  location                   = azurerm_resource_group.lab.location
  resource_group_name        = azurerm_resource_group.lab.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = true
}

# 3. Least-Privilege RBAC: Identity can ONLY read secrets, not manage the vault
resource "azurerm_role_assignment" "app_kv_secrets" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

# 4. Azure Policy Guardrail: Audit/enforce HTTPS on Storage Accounts in this RG
data "azurerm_policy_definition" "secure_transfer" {
  display_name = "Secure transfer to storage accounts should be enabled"
}

resource "azurerm_resource_group_policy_assignment" "secure_transfer" {
  name                 = "enforce-https-storage"
  resource_group_id    = azurerm_resource_group.lab.id
  policy_definition_id = data.azurerm_policy_definition.secure_transfer.id
}
