variable "allowed_ip" {
  type        = string
  description = "Public IP allowed through Storage firewall for Terraform data-plane reads"
  default     = "192.0.2.1" # Safe placeholder for CI; overridden locally via TF_VAR_allowed_ip
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-devsecops-lab"
  location = "australiaeast"

  tags = {
    environment = "lab"
    managed_by  = "terraform"
  }
}

resource "azurerm_log_analytics_workspace" "lab" {
  name                = "law-devsecops-${random_string.suffix.result}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_storage_account" "hardened" {
  #checkov:skip=CKV_AZURE_206:Lab environment uses LRS to minimize student credit usage
  #checkov:skip=CKV_AZURE_59:Network access restricted via network_rules default Deny; Private Endpoint coming in Milestone 3
  #checkov:skip=CKV2_AZURE_33:Private Endpoint will be added in Milestone 3 (network.tf)
  #checkov:skip=CKV2_AZURE_38:Blob soft-delete will be enabled alongside Private Endpoint in Milestone 3
  #checkov:skip=CKV_AZURE_33:Queue logging will be enabled alongside Private Endpoint in Milestone 3
  #checkov:skip=CKV2_AZURE_1:Non-critical lab data uses default Microsoft-Managed Keys (MMK)

  name                     = "stsecops${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # SC-500 hardening controls
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = [var.allowed_ip]
  }

  sas_policy {
    expiration_period = "00.01:00:00"
  }
}
