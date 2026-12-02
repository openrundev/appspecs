#!/bin/sh
# Package manager helper for the OpenRun Node.js specs.
#
#   sh node_pm.sh install        install the dependencies, including dev ones
#   sh node_pm.sh build [args]   run the build script, if there is one
#   sh node_pm.sh prune          remove the dev dependencies
#   sh node_pm.sh start          start the app (start script, else the main file)
#   sh node_pm.sh dev            start the app for dev mode (dev script, else the
#                                start script, else node --watch on the main file)
#
# npm, yarn or pnpm is picked from the lockfile, else from the packageManager
# field in package.json, else npm is used.
set -eu

if [ -f pnpm-lock.yaml ]; then
  PM=pnpm
elif [ -f yarn.lock ]; then
  PM=yarn
elif [ -f package-lock.json ] || [ -f npm-shrinkwrap.json ]; then
  PM=npm
else
  PM=$(node -p "(require('./package.json').packageManager || 'npm').split('@')[0]" 2>/dev/null || echo npm)
fi
case "$PM" in
  pnpm|yarn) ;;
  *) PM=npm ;;
esac

# Yarn Plug and Play projects have no node_modules, the app could then only be
# started through yarn. Use the node_modules linker, so that the app starts
# with npm or node in the final image. Yarn 1 ignores the setting
if [ "$PM" = "yarn" ]; then
  export YARN_NODE_LINKER=node-modules
fi

# Makes yarn or pnpm available. Called for the build time and dev mode
# commands only: the final image starts the app with npm or node, and its
# non-root user cannot install a package manager
need_pm() {
  if [ "$PM" != "npm" ] && ! command -v "$PM" >/dev/null 2>&1; then
    npm install -g "$PM"
  fi
}

has_script() {
  node -e "process.exit(require('./package.json').scripts?.[process.argv[1]] ? 0 : 1)" "$1"
}

# The file to run when there is no start script
main_file() {
  node -e "
    const fs = require('fs');
    const pkg = require('./package.json');
    const names = [pkg.main, 'server.js', 'index.js', 'app.js', 'dist/server.js', 'dist/index.js', 'build/index.js', 'src/server.js', 'src/index.js'];
    const found = names.find(n => n && fs.existsSync(n) && fs.statSync(n).isFile());
    if (!found) { console.error('No start script in package.json and no main file found'); process.exit(1); }
    console.log(found);"
}

yarn_major() {
  yarn --version | cut -d. -f1
}

cmd="${1:-}"
[ $# -gt 0 ] && shift

case "$cmd" in
  install)
    need_pm
    case "$PM" in
      pnpm)
        if [ -f pnpm-lock.yaml ]; then pnpm install --frozen-lockfile; else pnpm install; fi ;;
      yarn)
        if [ ! -f yarn.lock ]; then yarn install
        elif [ "$(yarn_major)" = "1" ]; then yarn install --frozen-lockfile
        else yarn install --immutable; fi ;;
      *)
        if [ -f package-lock.json ] || [ -f npm-shrinkwrap.json ]; then npm ci --no-audit --no-fund
        else npm install --no-audit --no-fund; fi ;;
    esac ;;
  build)
    need_pm
    if has_script build; then
      if [ "$PM" = "npm" ] && [ $# -gt 0 ]; then npm run build -- "$@"; else "$PM" run build "$@"; fi
    fi ;;
  prune)
    need_pm
    case "$PM" in
      pnpm) CI=true pnpm prune --prod ;;
      yarn)
        if [ "$(yarn_major)" = "1" ]; then yarn install --production --frozen-lockfile --ignore-scripts --prefer-offline
        else yarn workspaces focus --all --production; fi ;;
      *) npm prune --omit=dev --no-audit --no-fund ;;
    esac ;;
  start)
    if has_script start; then exec npm run start; fi
    exec node "$(main_file)" ;;
  dev)
    need_pm
    if has_script dev; then exec "$PM" run dev; fi
    # No dev script: the start script is how the app is started, the container
    # is restarted on a source change
    if has_script start; then exec "$PM" run start; fi
    exec node --watch "$(main_file)" ;;
  *)
    echo "usage: node_pm.sh install|build|prune|start|dev" >&2
    exit 1 ;;
esac
