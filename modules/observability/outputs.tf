output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "application_insights_connection_string" {
  description = "Application Insights connection string, or null when disabled."
  value       = try(azurerm_application_insights.this[0].connection_string, null)
  sensitive   = true
}

output "application_insights_id" {
  description = "Resource ID of Application Insights, or null when disabled."
  value       = try(azurerm_application_insights.this[0].id, null)
}
