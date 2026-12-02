#!/usr/bin/env bash
# Starts JupyterLab under the OpenRun app path (CL_APP_PATH).
#
# Jupyter's own token login is off by default: access is controlled by the
# auth configured for the app in OpenRun. Do not use this spec with auth
# "none" unless the JUPYTER_TOKEN param is set.
set -euo pipefail

# The final image starts as root. /app/work is a volume: a new volume can be
# owned by root (a Kubernetes persistent volume is), and then the notebooks
# could not be saved. Make it writable, then run Jupyter as the non-root user.
# In dev mode the container has no such user, and Jupyter runs as root
if [ "$(id -u)" = "0" ] && id nonroot >/dev/null 2>&1; then
  mkdir -p /app/work
  if [ "$(stat -c %U /app/work)" != "nonroot" ]; then
    chown nonroot:nonroot /app/work
  fi
  exec setpriv --reuid=nonroot --regid=nonroot --init-groups env HOME=/home/nonroot bash "$0" "$@"
fi

args=(--no-browser --ip=0.0.0.0 --port="${PORT:-8888}"
  --ServerApp.base_url="${CL_APP_PATH:-}/"
  --ServerApp.root_dir=/app
  --ServerApp.allow_remote_access=True
  --ServerApp.trust_xheaders=True
  --IdentityProvider.token="${JUPYTER_TOKEN:-}")
if [ "$(id -u)" = "0" ]; then
  args+=(--allow-root)
fi

# JUPYTER_ARGS can pass extra options
# shellcheck disable=SC2086
exec jupyter lab "${args[@]}" ${JUPYTER_ARGS:-}
