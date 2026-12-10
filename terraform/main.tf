# Snowflake objects for the commerce_marts dbt project.
# Validated with `terraform validate`. Not applied in CI (no live account).
#
# Provider credentials are expected via environment variables when applying:
#   SNOWFLAKE_ACCOUNT, SNOWFLAKE_USER, SNOWFLAKE_PASSWORD (or key-pair),
#   SNOWFLAKE_ROLE (typically ACCOUNTADMIN / SYSADMIN for bootstrap).

provider "snowflake" {
  # Configuration via env vars / ~/.snowflake — no secrets in this repo.
}

locals {
  schemas = ["RAW", "STAGING", "MARTS"]
}

resource "snowflake_database" "analytics" {
  name                        = var.database_name
  comment                     = "Synthetic commerce analytics for Drake Talley dbt portfolio (${var.environment})."
  data_retention_time_in_days = 1
}

resource "snowflake_schema" "layer" {
  for_each = toset(local.schemas)

  database = snowflake_database.analytics.name
  name     = each.value
  comment  = "dbt ${lower(each.value)} layer (${var.environment})."
}

resource "snowflake_warehouse" "transforming" {
  name           = var.warehouse_name
  warehouse_size = var.warehouse_size
  auto_suspend   = 60
  auto_resume    = true
  comment        = "dbt transform warehouse for ${var.project_name}."
}

resource "snowflake_account_role" "transformer" {
  name    = "${var.project_name}_TRANSFORMER"
  comment = "Role used by dbt to build staging and marts."
}

resource "snowflake_account_role" "reporter" {
  name    = "${var.project_name}_REPORTER"
  comment = "Read-only role for BI tools on marts."
}

resource "snowflake_grant_privileges_to_account_role" "transformer_database_usage" {
  account_role_name = snowflake_account_role.transformer.name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.analytics.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "transformer_warehouse_usage" {
  account_role_name = snowflake_account_role.transformer.name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.transforming.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "transformer_schema_all" {
  for_each = snowflake_schema.layer

  account_role_name = snowflake_account_role.transformer.name
  privileges        = ["USAGE", "CREATE TABLE", "CREATE VIEW", "CREATE STAGE"]
  on_schema {
    schema_name = "${snowflake_database.analytics.name}.${each.value.name}"
  }
}

resource "snowflake_grant_privileges_to_account_role" "reporter_database_usage" {
  account_role_name = snowflake_account_role.reporter.name
  privileges        = ["USAGE"]
  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.analytics.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "reporter_schema_usage" {
  for_each = snowflake_schema.layer

  account_role_name = snowflake_account_role.reporter.name
  privileges        = ["USAGE"]
  on_schema {
    schema_name = "${snowflake_database.analytics.name}.${each.value.name}"
  }
}

resource "snowflake_grant_privileges_to_account_role" "reporter_marts_select" {
  account_role_name = snowflake_account_role.reporter.name
  privileges        = ["SELECT"]
  on_schema_object {
    all {
      object_type_plural = "TABLES"
      in_schema          = "${snowflake_database.analytics.name}.MARTS"
    }
  }
  with_grant_option = false
}
