#!/bin/sh
# Starts the published ASP.NET Core app. PORT is set by OpenRun to the
# configured app port.
set -eu

export ASPNETCORE_URLS="http://0.0.0.0:${PORT:-8080}"

# The app assembly is the one which has a runtime config
config=$(ls /app/*.runtimeconfig.json 2>/dev/null | head -n 1)
if [ -z "$config" ]; then
  echo "No *.runtimeconfig.json found in /app, the project is not an executable project" >&2
  exit 1
fi

# shellcheck disable=SC2086
exec dotnet "${config%.runtimeconfig.json}.dll" ${APP_ARGS:-}
