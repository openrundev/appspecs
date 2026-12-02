#!/bin/sh
# Runs an MCP server and serves it over Streamable HTTP at /mcp.
#
#   transport=stdio (default)  the server speaks stdio, supergateway bridges it
#                              to Streamable HTTP
#   transport=http             the server speaks Streamable HTTP itself. It has
#                              to listen on 0.0.0.0 and the PORT env, and
#                              serve MCP at /mcp
#
# The server is started with the command param. Default is the start script
# of package.json, else the bin or main file.
set -eu

port="${PORT:-8000}"

if [ -n "${command:-}" ]; then
  cmd="$command"
elif node -e "process.exit(require('./package.json').scripts?.start ? 0 : 1)"; then
  # --silent keeps the npm banner out of the stdio stream
  cmd="npm run --silent start"
else
  cmd="node $(node -e "
    const fs = require('fs');
    const pkg = require('./package.json');
    const bin = typeof pkg.bin === 'string' ? pkg.bin : Object.values(pkg.bin || {})[0];
    const names = [bin, pkg.main, 'build/index.js', 'dist/index.js', 'index.js', 'server.js'];
    const found = names.find(n => n && fs.existsSync(n) && fs.statSync(n).isFile());
    if (!found) { console.error('No start script, bin or main file found, set the command param'); process.exit(1); }
    console.log(found);")"
fi

case "${transport:-stdio}" in
  stdio)
    exec supergateway --stdio "$cmd" --outputTransport streamableHttp --streamableHttpPath /mcp --port "$port" ;;
  http)
    exec sh -c "exec $cmd" ;;
  *)
    echo "Unknown transport ${transport}, use stdio or http" >&2
    exit 1 ;;
esac
