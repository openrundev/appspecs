#!/bin/sh
# Gradle helper for the OpenRun java-gradle spec.
#
#   sh gradle_build.sh build   build the app, copy the runnable jar to /out/app.jar
#   sh gradle_build.sh dev     run the app from source (dev mode)
#
# The Gradle wrapper is used when the source has one, else the gradle which
# the image provides.
set -eu

if [ -f ./gradlew ]; then
  gradle_cmd="sh ./gradlew"
else
  gradle_cmd="gradle"
fi

is_spring_boot() {
  grep -rqs "org.springframework.boot" --include='build.gradle' --include='build.gradle.kts' --include='*.versions.toml' .
}

case "${1:-}" in
  build)
    # assemble builds the jars without running the tests
    # shellcheck disable=SC2086
    $gradle_cmd --no-daemon ${GRADLE_TASK:-assemble}

    jar_file="${JAR_FILE:-}"
    if [ -z "$jar_file" ]; then
      # The runnable jar: the largest jar which is not a plain/sources/javadoc jar
      jar_file=$(find . -path '*/build/libs/*.jar' ! -name '*-plain.jar' ! -name '*-sources.jar' ! -name '*-javadoc.jar' -exec ls -S {} + | head -n 1)
    fi
    if [ -z "$jar_file" ] || [ ! -f "$jar_file" ]; then
      echo "No jar found under build/libs, set the JAR_FILE build arg (--carg JAR_FILE=path) to the jar which the build creates" >&2
      exit 1
    fi
    echo "Using jar $jar_file"
    mkdir -p /out && cp "$jar_file" /out/app.jar ;;
  dev)
    export SERVER_PORT="${SERVER_PORT:-${PORT:-8080}}"
    export SERVER_FORWARDHEADERSSTRATEGY="${SERVER_FORWARDHEADERSSTRATEGY:-framework}"
    if [ -n "${CL_APP_PATH:-}" ]; then
      export SERVER_SERVLET_CONTEXTPATH="${SERVER_SERVLET_CONTEXTPATH:-$CL_APP_PATH}"
      export SPRING_WEBFLUX_BASEPATH="${SPRING_WEBFLUX_BASEPATH:-$CL_APP_PATH}"
    fi
    if [ -n "${GRADLE_DEV_TASK:-}" ]; then task="$GRADLE_DEV_TASK"
    elif is_spring_boot; then task=bootRun
    else task=run; fi
    # shellcheck disable=SC2086
    exec $gradle_cmd --no-daemon $task ;;
  *)
    echo "usage: gradle_build.sh build|dev" >&2
    exit 1 ;;
esac
