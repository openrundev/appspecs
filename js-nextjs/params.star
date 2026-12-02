param("port", type=INT,
      description="The port the Next.js app is listening on (inside the container)", default=3000)

param("app_name", description="The name for the app", default="Next.js App")

param("health", description="The path used for the health check, it has to return a 200 status. It is relative to the app path when the app path is not stripped", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("strip_app", type=BOOLEAN,
      description="Whether to strip the OpenRun app path before proxying. Next.js serves under its basePath, so the path is not stripped by default",
      default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="sh node_pm.sh install && exec npx next dev -H 0.0.0.0 -p $PORT")

param("dev_reload",
      description="What a source change does in dev mode: none (next dev does fast refresh on its own, the default), restart (restart container) or recreate",
      default="none")
