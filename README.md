# Gatekeeper

A user check status API that determines whether an incoming request should be allowed through.

## Stack

- Ruby 4.0.3
- Rails 8.1 (API-only)
- PostgreSQL 16
- Redis 7
- RSpec + FactoryBot

Everything runs in Docker — you don't need Ruby, Postgres, or Redis installed locally.

## Getting started

```bash
make setup
```

That copies `.env.example` to `.env`, builds the images, creates and migrates the database.

## Day-to-day

Run `make` to see all available targets:

| Command | What it does |
|---|---|
| `make up` | Start the stack |
| `make down` | Stop the stack |
| `make logs` | Tail the app logs |
| `make console` | Rails console |
| `make shell` | Bash shell in the app container |
| `make rspec` | Run the test suite |
| `make migrate` | Run pending migrations |
| `make db-reset` | Drop, recreate, and migrate the dev DB |
| `make bundle` | `bundle install` inside the container |

## Configuration

Environment variables live in `.env` (gitignored). See `.env.example` for the template.
