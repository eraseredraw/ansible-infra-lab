SERVICE ?= app
FILE ?=

.PHONY: help check deploy backup restore status logs

help: ## Show available targets
	@grep -E '^[a-z-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-9s %s\n", $$1, $$2}'

check: ## Validate compose config (no running services needed)
	cp -n .env.example .env
	docker compose config -q

deploy: ## Recreate one service and wait for it to be healthy
	docker compose up -d --no-deps --pull always $(SERVICE)
	./scripts/wait-healthy.sh $(SERVICE)

backup: ## Dump the database before a migration
	./scripts/backup.sh

restore: ## Restore from FILE=backups/db-*.sql.gz
	test -n "$(FILE)" || { echo "set FILE=backups/db-*.sql.gz" >&2; exit 1; }
	./scripts/restore.sh $(FILE)

status: ## Show service state
	docker compose ps

logs: ## Follow logs of SERVICE
	docker compose logs -f $(SERVICE)
