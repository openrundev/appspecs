param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="ASP.NET Core App")

param("dotnet_version", description="The .NET version to use for the SDK and the runtime image", default="10.0")

param("PROJECT", description="The path of the project file to run, relative to the source root. Needed when the source has more than one web project", default="")

param("health", description="The path used for the health check, it has to return a 200 status", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("strip_app", type=BOOLEAN,
      description="Whether to strip the OpenRun app path before proxying. Disable for apps which call UsePathBase with the app path (CL_APP_PATH env)",
      default=True)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="exec sh dotnet_build.sh dev")

param("dev_reload",
      description="What a source change does in dev mode: none (dotnet watch applies the change or restarts the app on its own, the default), restart (restart container) or recreate",
      default="none")
