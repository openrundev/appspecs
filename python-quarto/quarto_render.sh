#!/bin/sh
# Renders the Quarto project, or document, into /site.
#
# TARGET (the app_file param) is the file or directory to render, relative to
# the source root. Default is the whole project. A source without a
# _quarto.yml is rendered as a default project.
set -eu

target="${TARGET:-}"
out=_openrun_site

if [ -f _quarto.yml ] || [ -f _quarto.yaml ]; then
  # shellcheck disable=SC2086
  quarto render $target --output-dir "$out"
else
  {
    echo "project:"
    echo "  output-dir: $out"
    if [ -n "$target" ]; then
      echo "  render:"
      echo "    - \"$target\""
    fi
  } > _quarto.yml
  quarto render
fi

mkdir -p /site && cp -a "$out/." /site/

# A single document becomes the index page
if [ ! -f /site/index.html ]; then
  pages=$(find /site -maxdepth 1 -name '*.html' | sort)
  if [ "$(echo "$pages" | grep -c .)" = "1" ]; then
    cp "$pages" /site/index.html
  fi
fi
