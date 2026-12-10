variable "project_name" {
  description = "Prefix used in Snowflake object names."
  type        = string
  default     = "COMMERCE"
}

variable "database_name" {
  description = "Analytics database for dbt models and seeds."
  type        = string
  default     = "COMMERCE_ANALYTICS"
}

variable "warehouse_name" {
  description = "Warehouse used by the dbt transformer role."
  type        = string
  default     = "TRANSFORMING_WH"
}

variable "warehouse_size" {
  description = "Snowflake warehouse size."
  type        = string
  default     = "XSMALL"
}

variable "environment" {
  description = "Logical environment label (dev, staging, prod)."
  type        = string
  default     = "dev"
}
