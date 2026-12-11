# commerce-marts-dbt

dbt project by **Drake Talley** for analytics engineering and data engineering portfolio work: staging models and marts on a **synthetic** commerce dataset (customers, products, orders, line items), with tests, docs, Snowflake object Terraform, and a DuckDB path so the project runs without a Snowflake account.

**[Live demo: https://commerce-marts-dbt.vercel.app](https://commerce-marts-dbt.vercel.app)** (synthetic data; lineage page built from this repo)

**GitHub:** [`https://github.com/cdtalley/commerce-marts-dbt`](https://github.com/cdtalley/commerce-marts-dbt)

SQL is written for the **Snowflake** dialect. **Local runs and CI use DuckDB.** Snowflake remains the configured production-style target in `profiles.yml` / `profiles.yml.example`.

![Lineage on the synthetic commerce dataset: seeds to staging views to dim_customers, fct_orders, fct_order_items and mart_customer_orders, with tests and docs (synthetic data)](docs/lineage.png)

## What is in the repo

| Path | Purpose |
|---|---|
| `seeds/` | Synthetic raw tables (`is_synthetic=true` on every row) |
| `models/staging/` | Views: cast, rename, lowercase status/segment |
| `models/marts/` | `dim_customers`, `fct_orders`, `fct_order_items`, `mart_customer_orders` |
| `tests/` | Singular test: order header totals must match sum of lines |
| `models/**/*.yml` | Schema tests (`unique`, `not_null`, `relationships`) and column docs |
| `models/staging/_sources.yml` | Source definitions for the raw layer |
| `profiles.yml` | DuckDB default + Snowflake placeholders |
| `terraform/` | Snowflake database, schemas, warehouse, roles, grants |
| `scripts/build_site.py` | Dark static lineage page (Vercel) |
| `.github/workflows/ci.yml` | `dbt build` on DuckDB + `terraform validate` |

## Quick start (DuckDB)

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export DBT_PROFILES_DIR=$PWD
dbt build --target duckdb
dbt docs generate --target duckdb
python3 scripts/build_site.py
```

Or: `make install build site`.

`DBT_PROFILES_DIR` must point at this repo (or copy `profiles.yml` to `~/.dbt/`).

## Snowflake target

1. Copy `profiles.yml.example` values into your profiles (or set the `SNOWFLAKE_*` env vars referenced in `profiles.yml`).
2. Apply Terraform against a real account when you have one (`cd terraform && terraform init && terraform apply`) — **not required** for local/CI.
3. Run `dbt build --target snowflake`.

No real credentials belong in this repository.

## Terraform

Defines:

- Database `COMMERCE_ANALYTICS`
- Schemas `RAW`, `STAGING`, `MARTS`
- Warehouse `TRANSFORMING_WH`
- Roles `COMMERCE_TRANSFORMER`, `COMMERCE_REPORTER` with usage/select grants

Validate without applying:

```bash
cd terraform
terraform init -backend=false
terraform validate
```

CI runs the same validate step.

## CI

GitHub Actions (`.github/workflows/ci.yml`):

1. Install `dbt-core` + `dbt-duckdb`, run `dbt build --target duckdb` (seeds, models, tests).
2. `terraform init -backend=false` and `terraform validate`.

## DuckDB vs Snowflake SQL

Models stick to portable SQL and dbt cross-database type macros (`dbt.type_string()`, `dbt.type_numeric()`, `dbt.type_timestamp()`, `dbt.type_int()`). Differences to be aware of if you extend the project:

| Topic | Snowflake | DuckDB (this CI path) |
|---|---|---|
| Custom schemas | Native schemas in the database | Supported; this project uses a `generate_schema_name` macro so `raw` / `staging` / `marts` are literal schema names |
| Booleans in seeds | Often stored/cast explicitly | CSV `true`/`false` cast with `cast(... as boolean)` |
| `date` from timestamp | `cast(ts as date)` | Same |
| Warehouse / roles | Real compute + RBAC (Terraform) | N/A — file-backed DuckDB database under `target/` |
| Semi-structured (`VARIANT`, `FLATTEN`) | Snowflake-native | Not used here; avoid adding without a DuckDB equivalent or a target-specific macro |
| `QUALIFY` | Supported | Supported in recent DuckDB; not used in these models |

If a future model needs a Snowflake-only function, wrap it in a macro with a DuckDB branch so CI keeps passing.

## Static page

`scripts/build_site.py` writes `site/index.html` (dark theme, favicon) showing lineage and the project inventory from `docs/project_inventory.json`. Deploy with Vercel (`vercel.json` → `outputDirectory: site`).

## License

MIT. Synthetic data only; no client or production records.
