#!/bin/sh
set -eu

export PORT="${PORT:-3000}"
export HOST="${HOST:-0.0.0.0}"
export HOSTNAME="${HOSTNAME:-0.0.0.0}"
# BASE_PATH is the path the app is served on, for an app which mounts its routes
# under a base path. The OpenRun proxy strips the app path by default
# (strip_app param), the app then gets requests at the root and BASE_PATH is /
case "${strip_app:-true}" in
  [Ff]alse|0|no) export BASE_PATH="${BASE_PATH:-${CL_APP_PATH:-/}}" ;;
  *) export BASE_PATH="${BASE_PATH:-/}" ;;
esac

if node -e "process.exit(require('./package.json').scripts?.start ? 0 : 1)"; then
  exec npm run start
fi

exec node dist/openrun-server.mjs
