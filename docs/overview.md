{% docs __overview__ %}
# commerce_marts

dbt project by **Drake Talley** for a synthetic commerce dataset (customers, products, orders, line items).

Local and CI runs use **DuckDB**. SQL is written for the **Snowflake** dialect so the same models can target a Snowflake warehouse defined in Terraform. See the repository README for DuckDB vs Snowflake differences.

All seed rows set `is_synthetic = true`. No production data is included.
{% enddocs %}
