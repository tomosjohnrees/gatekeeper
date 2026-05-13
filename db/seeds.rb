# Reference data lives in Redis, not Postgres. To seed the country whitelist:
#
#   bin/rails redis:seed_country_whitelist
#
# The list of ISO codes loaded is in config/country_whitelist.yml.
