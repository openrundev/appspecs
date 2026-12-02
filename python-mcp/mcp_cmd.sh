#!/usr/bin/env bash
# Runs an MCP server and serves it over Streamable HTTP at /mcp.
#
#   transport=stdio (default)  the server speaks stdio, mcp-proxy bridges it
#                              to Streamable HTTP
#   transport=http             the server speaks Streamable HTTP itself. It has
#                              to listen on 0.0.0.0 and the PORT env, and
#                              serve MCP at /mcp
#
# The server is started with the command param, default "python <app_file>".
set -euo pipefail

port="${PORT:-8000}"
cmd="${command:-python ${app_file:-server.py}}"

case "${transport:-stdio}" in
  stdio)
    # shellcheck disable=SC2086
    exec mcp-proxy --host 0.0.0.0 --port "$port" --pass-environment -- $cmd ;;
  http)
    # Host and port settings for the common Python MCP frameworks
    export HOST=0.0.0.0 FASTMCP_HOST=0.0.0.0 FASTMCP_PORT="$port"
    exec sh -c "exec $cmd" ;;
  *)
    echo "Unknown transport ${transport}, use stdio or http" >&2
    exit 1 ;;
esac
