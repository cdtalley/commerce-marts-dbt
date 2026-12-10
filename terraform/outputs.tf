output "database_name" {
  description = "Snowflake database for dbt."
  value       = snowflake_database.analytics.name
}

output "schema_names" {
  description = "Schemas created for raw, staging, and marts layers."
  value       = [for s in snowflake_schema.layer : s.name]
}

output "warehouse_name" {
  description = "Transform warehouse name."
  value       = snowflake_warehouse.transforming.name
}

output "transformer_role" {
  description = "Role for dbt runs."
  value       = snowflake_account_role.transformer.name
}

output "reporter_role" {
  description = "Read-only reporting role."
  value       = snowflake_account_role.reporter.name
}
