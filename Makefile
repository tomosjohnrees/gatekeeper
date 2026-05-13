.DEFAULT_GOAL := help
.PHONY: help setup build up down restart logs console shell test lint migrate db-reset seed bundle clean

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make \033[36m<target>\033[0m\n\nTargets:\n"} /^[a-zA-Z_-]+:.*?##/ {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

setup: ## First-time setup: copy .env, build images, create + migrate DB
	./bin/dev-setup

build: ## Build (or rebuild) the app image
	docker compose build

up: ## Start the stack in the foreground
	docker compose up

down: ## Stop the stack and remove containers
	docker compose down

restart: ## Restart the app container
	docker compose restart app

logs: ## Tail logs for the app container
	docker compose logs -f app

console: ## Open a Rails console
	docker compose run --rm app bin/rails console

shell: ## Open a bash shell in the app container
	docker compose run --rm app bash

test: ## Run the full test suite
	docker compose run --rm app bundle exec rspec

lint: ## Run the linter
	docker compose run --rm app bundle exec rubocop

migrate: ## Run pending DB migrations
	docker compose run --rm app bin/rails db:migrate

db-reset: ## Drop, recreate, and migrate the development DB
	docker compose run --rm app bin/rails db:drop db:create db:migrate

seed: ## Seed the Redis country whitelist from config/country_whitelist.yml
	docker compose run --rm app bin/rails redis:seed_country_whitelist

bundle: ## Run bundle install inside the app container
	docker compose run --rm app bundle install

clean: ## Remove all containers, volumes, images, and orphans for this project
	docker compose down -v --rmi all --remove-orphans
