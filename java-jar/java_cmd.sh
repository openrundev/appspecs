#!/bin/sh
# Starts a runnable jar. PORT is set by OpenRun to the configured app port.
#
# The jar is the jar param, else /app/app.jar, else the only jar found under
# the app directory.
set -eu

port="${PORT:-8080}"

# The port and bind address settings of the common frameworks
export SERVER_PORT="${SERVER_PORT:-$port}"
export QUARKUS_HTTP_PORT="${QUARKUS_HTTP_PORT:-$port}"
export QUARKUS_HTTP_HOST="${QUARKUS_HTTP_HOST:-0.0.0.0}"
export MICRONAUT_SERVER_PORT="${MICRONAUT_SERVER_PORT:-$port}"

# Spring Boot: use the X-Forwarded-* headers which OpenRun sets, so that the
# urls and redirects the app generates have the original scheme and host
export SERVER_FORWARDHEADERSSTRATEGY="${SERVER_FORWARDHEADERSSTRATEGY:-framework}"

# Spring Boot: for an app installed on a path, serve under the app path
# (server.servlet.context-path for servlet apps, spring.webflux.base-path for
# WebFlux apps). OpenRun does not strip the app path for this spec
if [ -n "${CL_APP_PATH:-}" ]; then
  export SERVER_SERVLET_CONTEXTPATH="${SERVER_SERVLET_CONTEXTPATH:-$CL_APP_PATH}"
  export SPRING_WEBFLUX_BASEPATH="${SPRING_WEBFLUX_BASEPATH:-$CL_APP_PATH}"
fi

jar_file="${jar:-}"
if [ -z "$jar_file" ] && [ -f /app/app.jar ]; then
  jar_file=/app/app.jar
fi
if [ -z "$jar_file" ]; then
  jars=$(find /app -maxdepth 4 -name '*.jar' ! -name '*-plain.jar' ! -name '*-sources.jar' ! -name '*-javadoc.jar' ! -name 'gradle-wrapper.jar' ! -name 'maven-wrapper.jar' ! -path '*/lib/*' | sort)
  if [ "$(echo "$jars" | grep -c .)" != "1" ]; then
    echo "Expected one jar file under /app, set the jar param to select the jar to run. Found:" >&2
    echo "$jars" >&2
    exit 1
  fi
  jar_file="$jars"
fi

# JAVA_OPTS sets the JVM options, APP_ARGS the arguments for the app
# shellcheck disable=SC2086
exec java ${JAVA_OPTS:--XX:MaxRAMPercentage=75} -jar "$jar_file" ${APP_ARGS:-}
