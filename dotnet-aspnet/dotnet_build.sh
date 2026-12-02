#!/bin/sh
# Build helper for the OpenRun dotnet-aspnet spec.
#
#   sh dotnet_build.sh publish   publish the web project into /out
#   sh dotnet_build.sh dev       run the web project with dotnet watch (dev mode)
#
# The project is the PROJECT build arg/param (path of the project file). When
# not set, it is the only web project in the source, else the only project.
set -eu

find_project() {
  if [ -n "${PROJECT:-}" ]; then
    echo "$PROJECT"
    return
  fi
  all=$(find . \( -name '*.csproj' -o -name '*.fsproj' -o -name '*.vbproj' \) ! -path '*/obj/*' ! -path '*/bin/*' | sort)
  web=""
  for f in $all; do
    if grep -qE 'Sdk="Microsoft\.NET\.Sdk\.(Web|BlazorWebAssembly)"' "$f"; then
      web="$web $f"
    fi
  done
  # shellcheck disable=SC2086
  set -- $web
  if [ $# -eq 1 ]; then echo "$1"; return; fi
  if [ $# -eq 0 ]; then
    # shellcheck disable=SC2086
    set -- $all
    if [ $# -eq 1 ]; then echo "$1"; return; fi
  fi
  echo "Could not select the project to run, set the PROJECT param to the path of the project file (--param PROJECT=src/Web/Web.csproj). Found:" >&2
  echo "$all" >&2
  exit 1
}

project=$(find_project)
echo "Using project $project"

case "${1:-}" in
  publish)
    dotnet publish "$project" -c Release -o /out -p:UseAppHost=false ;;
  dev)
    export ASPNETCORE_ENVIRONMENT="${ASPNETCORE_ENVIRONMENT:-Development}"
    export ASPNETCORE_URLS="http://0.0.0.0:${PORT:-8080}"
    # File change events are not always delivered for a bind mounted source
    export DOTNET_USE_POLLING_FILE_WATCHER=1
    export DOTNET_WATCH_RESTART_ON_RUDE_EDIT=1
    exec dotnet watch --non-interactive --project "$project" run --no-launch-profile ;;
  *)
    echo "usage: dotnet_build.sh publish|dev" >&2
    exit 1 ;;
esac
