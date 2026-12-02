#!/usr/bin/env bash
# Starts the FastAPI app with uvicorn. The app is served under the OpenRun app
# path (CL_APP_PATH) using the ASGI root_path, so the API docs and url_for work
# for path level and domain level apps.
set -euo pipefail

# APP_MODULE is module:variable. When not set, look in the usual locations
if [ -z "${APP_MODULE:-}" ]; then
  for candidate in main.py:main app.py:app app/main.py:app.main src/main.py:src.main api/main.py:api.main; do
    if [ -f "${candidate%%:*}" ]; then
      APP_MODULE="${candidate##*:}:app"
      break
    fi
  done
fi
if [ -z "${APP_MODULE:-}" ]; then
  echo "Could not find the FastAPI app, set the APP_MODULE param (for example main:app)" >&2
  exit 1
fi

args=(--root-path "${CL_APP_PATH:-}" --host 0.0.0.0 --port "${PORT:-8000}" --proxy-headers --forwarded-allow-ips "*")
if [ "${OPENRUN_DEV:-}" = "1" ]; then
  # uvicorn reloads on source changes; reload needs a single process
  args+=(--reload)
else
  args+=(--workers "${WORKERS:-2}")
fi

exec uvicorn "${args[@]}" "$APP_MODULE"
