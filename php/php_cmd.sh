#!/usr/bin/env bash
# Starts FrankenPHP for the app. The document root is the document_root
# param; when not set it is public/ (or web/) if that exists, else the
# source root.
set -euo pipefail

root="${document_root:-}"
if [ -z "$root" ]; then
  root="."
  for candidate in public web public_html; do
    if [ -d "/app/$candidate" ]; then
      root="$candidate"
      break
    fi
  done
fi
DOCUMENT_ROOT="$(cd "/app/$root" && pwd)"
export DOCUMENT_ROOT

exec frankenphp run --config /etc/openrun/Caddyfile --adapter caddyfile
