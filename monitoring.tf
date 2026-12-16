data "azurerm_subscription" "current" {}

# 1. Stream Key Vault audit events & metrics to Log Analytics
resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                       = "diag-kv-to-law"
  target_resource_id         = azurerm_key_vault.lab.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab.id

  enabled_log {
    category = "AuditEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# 2. Stream Subscription Activity Logs (RBAC changes, Policy events, Admin actions)
resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "diag-activity-to-law"
  target_resource_id         = data.azurerm_subscription.current.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab.id

  enabled_log {
    category = "Administrative"
  }

  enabled_log {
    category = "Security"
  }

  enabled_log {
    category = "Policy"
  }
}

# 3. Defender for Cloud Security Contact (Free)
variable "security_contact_email" {
  type        = string
  description = "Email for Defender for Cloud security alerts"
  default     = "security-alerts@example.com"
}

variable "security_contact_phone" {
  type        = string
  description = "Phone number for Defender for Cloud security alerts"
  default     = "+61-400-000-000"
}

resource "azurerm_security_center_contact" "default" {
  name                = "default"
  email               = var.security_contact_email
  phone               = var.security_contact_phone
  alert_notifications = true
  alerts_to_admins    = true
}
