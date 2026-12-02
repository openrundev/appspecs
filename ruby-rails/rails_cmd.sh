#!/usr/bin/env bash
# Prepares and starts a Rails app. PORT is set by OpenRun to the configured
# app port, CL_APP_PATH to the app path (empty for a domain level app).
set -euo pipefail
cd /app

# Asset urls get the app path too
if [ -n "${CL_APP_PATH:-}" ]; then
  export RAILS_RELATIVE_URL_ROOT="${RAILS_RELATIVE_URL_ROOT:-$CL_APP_PATH}"
fi

if [ "${RAILS_ENV:-}" = "development" ]; then
  # Allow the app host, development mode accepts only localhost names
  host="$(echo "${CL_APP_URL:-}" | sed -E 's#^[a-z]+://([^/:]+).*#\1#')"
  export RAILS_DEVELOPMENT_HOSTS="${RAILS_DEVELOPMENT_HOSTS:-$host}"
elif [ -z "${SECRET_KEY_BASE:-}" ] && [ -z "${RAILS_MASTER_KEY:-}" ] && [ ! -f config/master.key ]; then
  echo "SECRET_KEY_BASE is not set, generating a key for this container. Sessions do not survive a restart: set the SECRET_KEY_BASE param (bin/rails secret), or RAILS_MASTER_KEY, for a real deployment" >&2
  SECRET_KEY_BASE="$(ruby -rsecurerandom -e 'print SecureRandom.hex(64)')"
  export SECRET_KEY_BASE
fi

case "${migrate:-true}" in
  [Tt]rue|1|yes) bundle exec rails db:prepare ;;
esac

rm -f tmp/pids/server.pid
exec bundle exec rails server -b 0.0.0.0 -p "${PORT:-3000}" -c openrun_config.ru
