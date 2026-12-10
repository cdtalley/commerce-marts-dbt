.PHONY: install build test docs site terraform-validate clean

export DBT_PROFILES_DIR ?= $(CURDIR)

install:
	python3 -m pip install -r requirements.txt

build:
	dbt build --target duckdb

test:
	dbt test --target duckdb

docs:
	dbt docs generate --target duckdb

site:
	python3 scripts/build_site.py

terraform-validate:
	cd terraform && terraform init -backend=false && terraform validate

clean:
	dbt clean
	rm -f target/commerce_marts.duckdb target/commerce_marts.duckdb.wal
