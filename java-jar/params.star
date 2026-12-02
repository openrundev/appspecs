param("port", type=INT,
      description="The port the app is listening on (inside the container). It is passed to the app as the PORT env, and as the port setting of Spring Boot, Quarkus and Micronaut", default=8080)

param("app_name", description="The name for the app", default="Java App")

param("java_version", description="The Java (Temurin) version to use for build and runtime", default="21")

param("health", description="The path used for the health check, it has to return a 200 status. It is relative to the app path, unless strip_app is set", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("strip_app", type=BOOLEAN,
      description="Whether to strip the OpenRun app path before proxying. The default is false: a Spring Boot app is started with the app path as its context path, and serves under it. Set to true for an app which expects requests at the root",
      default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("jar", description="The jar to run, relative to the source root. Default is app.jar, else the only jar in the source", default="")

param("dev_command",
      description="The command used to start the app in dev mode, run with the app source mounted",
      default="exec sh java_cmd.sh")

param("dev_reload",
      description="What a source change does in dev mode: restart (restart container, the default, a rebuilt jar is picked up), none or recreate",
      default="restart")
