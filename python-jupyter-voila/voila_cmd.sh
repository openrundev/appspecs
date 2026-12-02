#!/usr/bin/env bash
# Serves a notebook, or a directory of notebooks, as a web app with Voila.
# The app is served under the OpenRun app path (CL_APP_PATH).
set -euo pipefail

args=(--no-browser --port="${PORT:-8866}" --Voila.ip=0.0.0.0 --base_url="${CL_APP_PATH:-}/")
if [ "${OPENRUN_DEV:-}" = "1" ]; then
  # Reload the page when the notebook file changes
  args+=(--autoreload=True)
fi

# VOILA_ARGS can pass extra options, for example --theme=dark --template=material
# shellcheck disable=SC2086
exec voila "${args[@]}" ${VOILA_ARGS:-} "${app_file:-.}"
