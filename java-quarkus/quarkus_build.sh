#!/bin/sh
# Build helper for the OpenRun java-quarkus spec. Maven is used when the
# source has a pom.xml, else Gradle (with the Gradle wrapper of the source).
#
#   sh quarkus_build.sh build   build the app into /out/quarkus-app
#   sh quarkus_build.sh dev     run quarkus dev mode from source
#
# BASE_PATH (build) / CL_APP_PATH (dev) is the app path, it is set as the
# Quarkus http root path so that the app is served under it.
set -eu

if [ -f pom.xml ]; then
  if [ -f ./mvnw ]; then tool="sh ./mvnw"; else tool="mvn"; fi
  kind=maven
elif [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  if [ ! -f ./gradlew ]; then
    echo "A Gradle build needs the Gradle wrapper (gradlew) in the source" >&2
    exit 1
  fi
  tool="sh ./gradlew"
  kind=gradle
else
  echo "No pom.xml or build.gradle found in the source root" >&2
  exit 1
fi

case "${1:-}" in
  build)
    root_path="${BASE_PATH:-}/"
    if [ "$kind" = "maven" ]; then
      $tool -B -q package -DskipTests -Dquarkus.http.root-path="$root_path"
      out=target/quarkus-app
    else
      $tool --no-daemon build -x test -Dquarkus.http.root-path="$root_path"
      out=build/quarkus-app
    fi
    if [ ! -f "$out/quarkus-run.jar" ]; then
      echo "The build did not create $out/quarkus-run.jar. The spec needs the default jar packaging (fast-jar)" >&2
      exit 1
    fi
    mkdir -p /out && cp -a "$out" /out/quarkus-app ;;
  dev)
    props="-Dquarkus.http.host=0.0.0.0 -Dquarkus.http.port=${PORT:-8080} -Dquarkus.http.root-path=${CL_APP_PATH:-}/ -Dquarkus.console.enabled=false -Dquarkus.analytics.disabled=true"
    if [ "$kind" = "maven" ]; then
      # shellcheck disable=SC2086
      exec $tool -B quarkus:dev $props
    else
      # shellcheck disable=SC2086
      exec $tool --no-daemon quarkusDev $props
    fi ;;
  *)
    echo "usage: quarkus_build.sh build|dev" >&2
    exit 1 ;;
esac
