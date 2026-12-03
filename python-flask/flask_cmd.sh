#!/usr/bin/env bash
# Starts a Flask app with gunicorn. PORT is set by OpenRun to the configured
# app port, CL_APP_PATH to the app path (empty for a domain level app).
#
# The app path is not stripped by the OpenRun proxy. openrun_flask.py passes
# it to the app as SCRIPT_NAME, so url_for(), redirects and static urls
# include it. The scheme is taken from the X-Forwarded-Proto header set by
# the proxy.
set -euo pipefail

args=(--bind "0.0.0.0:${PORT:-5000}" --forwarded-allow-ips "*")
if [ "${OPENRUN_DEV:-}" = "1" ]; then
  # Dev mode: one worker, restarted when the source changes
  args+=(--reload --workers 1 --threads "${THREADS:-4}")
else
  # One worker by default, with threads: like the flask command, the app is
  # imported once, so start up code in the module (create tables, load data)
  # does not run in several processes at the same time
  args+=(--workers "${WORKERS:-1}" --threads "${THREADS:-4}")
fi

exec gunicorn "${args[@]}" openrun_flask:application
