param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="Spring Boot App")

param("health", description="The path used for the health check, it has to return a 200 status. It is relative to the app path, unless strip_app is set", default="/")

param("java_version", description="The Java (Temurin) version to use for build and runtime", default="21")

param("dev_command",
      description="The command used to start the app in dev mode, run in the build stage with the source mounted",
      default="""export SERVER_FORWARDHEADERSSTRATEGY=framework; if [ -n "$CL_APP_PATH" ]; then export SERVER_SERVLET_CONTEXTPATH="$CL_APP_PATH" SPRING_WEBFLUX_BASEPATH="$CL_APP_PATH"; fi; if [ -f ./mvnw ]; then mvn="sh ./mvnw"; else mvn=mvn; fi; exec $mvn -B spring-boot:run -Dspring-boot.run.arguments=--server.port=${PORT}""")

param("dev_reload",
      description="What a source change does in dev mode: restart (restart container), none (framework hot reload handles it) or recreate",
      default="restart")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("strip_app", type=BOOLEAN,
      description="Whether to strip the OpenRun app path before proxying. The default is false: the app is started with the app path as its context path, and serves under it. Set to true for an app which expects requests at the root",
      default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])
