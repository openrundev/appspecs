#!/bin/sh
# Dev mode: runs quarto preview, which renders the changed documents and
# reloads the page. The target is the app_file param; default is the Quarto
# project, or the first document when the source is not a project.
set -eu

target="${app_file:-}"
if [ -z "$target" ] && [ ! -f _quarto.yml ] && [ ! -f _quarto.yaml ]; then
  if [ -f index.qmd ]; then
    target=index.qmd
  else
    target=$(find . -maxdepth 1 \( -name '*.qmd' -o -name '*.ipynb' -o -name '*.Rmd' \) | sort | head -n 1)
  fi
fi

# shellcheck disable=SC2086
exec quarto preview $target --no-browser --host 0.0.0.0 --port "${PORT:-8080}"
