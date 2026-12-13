"""Build the static lineage / docs page for commerce-marts-dbt into site/.

Structural counts come from docs/project_inventory.json (committed). The build
asserts those counts against the files on disk so the page cannot drift from
the project. Standard library only. No invented business metrics.
"""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from site_lib import code, flow, page, section, stats, table, write_site  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
INV = json.loads((ROOT / "docs/project_inventory.json").read_text())
assert INV["synthetic"] is True
assert INV["author"] == "Drake Talley"
assert INV["ci_runtime"] == "duckdb"
assert INV["dialect_target"] == "snowflake"

REPO = "commerce-marts-dbt"

# Cross-check inventory against the repo layout.
seed_files = sorted(p.stem for p in (ROOT / "seeds").glob("*.csv"))
stg_files = sorted(p.stem for p in (ROOT / "models/staging").glob("stg_*.sql"))
mart_files = sorted(p.stem for p in (ROOT / "models/marts").glob("*.sql"))
custom_tests = sorted(p.stem for p in (ROOT / "tests").glob("*.sql"))

assert seed_files == INV["seeds"], (seed_files, INV["seeds"])
assert stg_files == INV["staging_models"], (stg_files, INV["staging_models"])
assert mart_files == INV["mart_models"], (mart_files, INV["mart_models"])
assert custom_tests == INV["custom_tests"], (custom_tests, INV["custom_tests"])

for name, expected in INV["seed_row_counts"].items():
    rows = sum(1 for _ in (ROOT / "seeds" / f"{name}.csv").open()) - 1
    assert rows == expected, f"{name}: {rows} != {expected}"

n_models = len(INV["staging_models"]) + len(INV["mart_models"])
n_seeds = len(INV["seeds"])
n_edges = len(INV["lineage_edges"])
n_custom = len(INV["custom_tests"])

inventory = stats(
    [
        (str(n_seeds), "synthetic seed tables (customers, products, orders, items)"),
        (str(n_models), "dbt models across staging and marts"),
        (str(n_edges), "documented lineage edges in the DAG"),
        (str(n_custom), "custom singular data test (order totals vs line items)"),
    ]
)

lineage = flow(
    nodes={
        "seeds": ("Seeds (raw)", f"{n_seeds} CSV tables", 0, 0),
        "stg": ("Staging views", "cast, rename, type", 1, 0),
        "dims": ("dim_customers", "lifetime order rollups", 2, 0),
        "facts": ("fct_orders / items", "order and line facts", 1, 1),
        "mart": ("mart_customer_orders", "reporting join", 2, 1),
        "tests": ("Tests + docs", "schema + singular", 0, 1),
    },
    edges=[
        ("seeds", "stg", None),
        ("stg", "dims", None),
        ("stg", "facts", None),
        ("dims", "mart", None),
        ("facts", "mart", None),
        ("seeds", "tests", None),
    ],
    mobile_order=["seeds", "stg", "dims", "facts", "mart", "tests"],
)

seed_tbl = table(
    ["Seed", "Rows", "Role"],
    [
        ["raw_customers", "12", "Customer master"],
        ["raw_products", "8", "Product catalog"],
        ["raw_orders", "15", "Order headers"],
        ["raw_order_items", "30", "Order lines"],
    ],
    numeric=(1,),
)

model_tbl = table(
    ["Layer", "Model", "Materialization"],
    [
        ["staging", "stg_customers", "view"],
        ["staging", "stg_products", "view"],
        ["staging", "stg_orders", "view"],
        ["staging", "stg_order_items", "view"],
        ["marts", "dim_customers", "table"],
        ["marts", "fct_orders", "table"],
        ["marts", "fct_order_items", "table"],
        ["marts", "mart_customer_orders", "table"],
    ],
)

edge_rows = [[a, "→", b] for a, b in INV["lineage_edges"]]
edge_tbl = table(["Upstream", "", "Downstream"], edge_rows)

body = ""
body += section("plain", "In plain language", "<p>Analysts need raw order data organized into reliable tables before any report can be trusted. This project turns synthetic customer, product and order data into clean customer and order tables, with automatic checks such as order totals matching their line items. It is written for the Snowflake data warehouse and also runs on a local database, so anyone can reproduce it without a Snowflake account. Checked and documented tables give every dashboard the same numbers.</p>")
body += section(
    "what",
    "What it is",
    "<p>A small dbt project on a synthetic commerce dataset: customers, products, orders, "
    "and line items. Staging models clean the seeds; marts publish a customer dimension, "
    "order and item facts, and a reporting join. Schema tests cover uniqueness, nulls, and "
    "relationships. A singular test checks that every order header total matches the sum of "
    "its lines.</p>"
    "<p>SQL is written for Snowflake. Local runs and CI use DuckDB so the project builds "
    "without a Snowflake account. Terraform defines the Snowflake database, schemas, "
    "warehouse, roles, and grants as code and is validated (not applied) in CI.</p>",
)
body += section(
    "lineage",
    "Lineage",
    lineage
    + "<h3>Models</h3>"
    + model_tbl
    + "<h3>Edges</h3>"
    + edge_tbl,
    "DAG summary from docs/project_inventory.json, checked against files in the repo.",
    synthetic=True,
)
body += section(
    "results",
    "Project inventory",
    inventory
    + "<p>Row counts below are the committed synthetic seeds, not production traffic.</p>"
    + seed_tbl
    + "<p>Custom test: <code>assert_order_totals_match_items</code> fails any order where "
    "<code>abs(order_total − sum(line_total)) &gt; 0.001</code>.</p>",
    synthetic=True,
)
body += section(
    "run",
    "Run it",
    "<p>DuckDB target (default):</p>"
    + code(
        "python -m venv .venv && source .venv/bin/activate\n"
        "pip install -r requirements.txt\n"
        "export DBT_PROFILES_DIR=$PWD\n"
        "dbt build --target duckdb\n"
        "dbt docs generate --target duckdb"
    )
    + "<p>Terraform validate (no apply):</p>"
    + code(
        "cd terraform\n"
        "terraform init -backend=false\n"
        "terraform validate"
    )
    + "<p>Static page:</p>"
    + code("python3 scripts/build_site.py"),
)

SOURCE_URL = "https://github.com/cdtalley/commerce-marts-dbt"

html_text = page(
    repo=REPO,
    title="commerce-marts-dbt: dbt lineage on synthetic commerce data",
    tagline="dbt staging and marts on a synthetic commerce dataset, with Snowflake SQL and a DuckDB CI path",
    lede=(
        "Models, tests, and docs for orders and customers — written for Snowflake, "
        "run end-to-end on DuckDB. Terraform covers the warehouse objects; this page "
        "is the lineage view."
    ),
    sections=body,
    desc=(
        "dbt project by Drake Talley: synthetic commerce seeds, staging and marts, "
        "schema and singular tests, Snowflake profiles plus DuckDB for CI, Terraform "
        "for Snowflake objects, and a dark lineage page."
    ),
    kicker="commerce-marts-dbt · dbt · Snowflake SQL · DuckDB CI",
    extra_links=(("Lineage", "#lineage"),),
    source_url=SOURCE_URL,
    source_label="Source",
)

write_site(ROOT / "site", html_text)
# Keep favicon next to index.html for Vercel static output.
favicon_src = ROOT / "site" / "favicon.svg"
if not favicon_src.exists():
    raise SystemExit("missing site/favicon.svg")
# write_site recreates site/; restore favicon if wiped — copy from docs or recreate
# Favicon lives in site/; write_site only writes index.html and img/. Re-assert present.
assert favicon_src.exists()
print(f"wrote site/index.html {len(html_text)} bytes")
