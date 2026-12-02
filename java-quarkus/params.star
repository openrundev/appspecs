param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="Quarkus App")

param("java_version", description="The Java (Temurin) version to use for build and runtime", default="21")

param("health", description="The path used for the health check, relative to the app path. It has to return a 200 status", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the toolchain stage with the app source mounted",
      default="exec sh quarkus_build.sh dev")

param("dev_reload",
      description="What a source change does in dev mode: none (quarkus dev recompiles changed code on the next request, the default), restart (restart container) or recreate",
      default="none")
