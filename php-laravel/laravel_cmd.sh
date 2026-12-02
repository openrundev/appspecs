#!/usr/bin/env bash
# Prepares and starts a Laravel app with FrankenPHP.
set -euo pipefail
cd /app

env_value() {
  # The value of a setting: the container env, else the .env file
  local value="${!1:-}"
  if [ -z "$value" ] && [ -f .env ]; then
    value="$(grep -E "^$1=" .env | tail -n 1 | cut -d= -f2- | tr -d '"' || true)"
  fi
  echo "$value"
}

if [ ! -f .env ] && [ -f .env.example ]; then
  cp .env.example .env
fi

# The app url is the OpenRun app url, unless it is set with a param
export APP_URL="${APP_URL:-${CL_APP_URL:-http://localhost}}"

if [ -z "$(env_value APP_KEY)" ]; then
  echo "APP_KEY is not set, generating a key for this container. Sessions and encrypted data do not survive a restart: set the APP_KEY param (php artisan key:generate --show) for a real deployment" >&2
  touch .env
  grep -q '^APP_KEY=' .env || echo "APP_KEY=" >> .env
  php artisan key:generate --force --no-interaction
fi

if [ "$(env_value DB_CONNECTION)" = "sqlite" ]; then
  db="$(env_value DB_DATABASE)"
  db="${db:-database/database.sqlite}"
  mkdir -p "$(dirname "$db")" && touch "$db"
fi

case "${migrate:-true}" in
  [Tt]rue|1|yes) php artisan migrate --force --no-interaction ;;
esac

if [ "${OPENRUN_DEV:-}" != "1" ]; then
  # Cache the config, routes and views. This runs at start, the config
  # depends on the container env
  php artisan optimize || echo "php artisan optimize failed, continuing without the caches" >&2
  if [ -n "${CL_APP_PATH:-}" ]; then
    # With cached routes Laravel does not match the root url of an app which
    # is installed on a path (it returns a 405), so the routes are not cached
    php artisan route:clear || true
  fi
fi

exec frankenphp run --config /etc/openrun/Caddyfile --adapter caddyfile
