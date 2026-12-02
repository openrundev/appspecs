param("port", type=INT,
      description="The port the app is listening on (inside the container). It is passed to the app as the PORT env", default=3000)

param("app_name", description="The name for the app", default="Node App")

param("health", description="The path used for the health check, it has to return a 200 status", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("strip_app", type=BOOLEAN,
      description="Whether to strip the OpenRun app path before proxying. Disable for apps which serve under the app path themselves (CL_APP_PATH env)",
      default=True)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="sh node_pm.sh install && exec sh node_pm.sh dev")

param("dev_reload",
      description="What a source change does in dev mode: restart (restart container, the default), none (the app's dev script reloads on its own, e.g. nodemon, tsx watch or node --watch) or recreate",
      default="restart")
