#!/usr/bin/env bash
# Starts the Django app with gunicorn. openrun_django.py applies the settings
# which are needed to run behind OpenRun.
set -euo pipefail

# Static files are collected during the image build. If that could not run
# (settings which need runtime env values), collect them now
if [ ! -f /app/.openrun_static_done ]; then
  python openrun_django.py collectstatic --noinput || echo "collectstatic failed, static files might not be served" >&2
fi

case "${migrate:-true}" in
  [Tt]rue|1|yes) python openrun_django.py migrate --noinput ;;
esac

exec gunicorn --bind "0.0.0.0:${PORT:-8000}" --workers "${WORKERS:-2}" --access-logfile - openrun_django:application
