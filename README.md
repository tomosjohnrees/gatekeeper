# Gatekeeper

A Rails API that decides whether an incoming user request should be allowed through. Given a device identifier (IDFA), whether the device is rooted, the request IP, and the country (from `CF-IPCountry`), Gatekeeper runs the request through a chain of eligibility rules (country whitelist, rooted-device check, IP reputation via [vpnapi.io](https://vpnapi.io)) and records the verdict against the user.

## Prerequisites

Everything runs in Docker, so all you need on the host is:

- Docker Desktop (or any recent Docker Engine with Compose v2)
- `make`

The stack itself runs Ruby 4.0, Rails 8.1, PostgreSQL 16, and Redis 7 inside containers.

## Setup

```bash
make setup
```

That copies `.env.example` → `.env`, builds the images, creates and migrates the database, and seeds the Redis country whitelist. Add your `VPNAPI_KEY` to `.env` before running it for live IP-reputation lookups (the rest of the stack works without it).

## Running the server

```bash
make up
```

The API is then served on `http://localhost:3000`.

## Running the tests

```bash
make test       # RSpec
make lint       # Rubocop
```

See `make help` for the rest of the day-to-day targets (`console`, `shell`, `logs`, `migrate`, `db-reset`, `seed`, `bundle`).

## Example request

```bash
curl -i -X POST http://localhost:3000/v1/user/check_status \
  -H "Content-Type: application/json" \
  -H "CF-IPCountry: GB" \
  -d '{"idfa": "550e8400-e29b-41d4-a716-446655440000", "rooted_device": false}'
```

Response:

```json
{ "ban_status": "not_banned" }
```

`ban_status` is `"not_banned"` if every eligibility rule passes, `"banned"` otherwise. Once a user is banned they stay banned on subsequent requests.

## Seeding the country whitelist

The country rule reads from a Redis set populated from `config/country_whitelist.yml`. `make setup` runs the seed for you; re-run it any time you edit the YAML:

```bash
make seed
# or, inside the container:
bin/rails redis:seed_country_whitelist
```

The default list is `GB, US, CA, AU, IE, NZ` — edit `config/country_whitelist.yml` to change it.

## Environment variables

`.env` is loaded into the app container by Docker Compose. Only `VPNAPI_KEY` needs to be set by hand; the rest are wired up automatically when you run via `make`.

| Name | Purpose | Example |
| --- | --- | --- |
| `VPNAPI_KEY` | API key for [vpnapi.io](https://vpnapi.io) proxy/VPN/Tor lookups | `abc123…` |
| `DATABASE_URL` | Postgres connection string (overrides `config/database.yml`) | `postgres://postgres:postgres@localhost:5432/gatekeeper_development` |
| `REDIS_URL` | Redis connection string | `redis://localhost:6379/0` |
