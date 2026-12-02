param("port", type=INT,
      description="The port the app is served on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="Vite App")

param("output_dir", description="The directory the build writes to, relative to the source root", default="dist")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="""sh node_pm.sh install; export __VITE_ADDITIONAL_SERVER_ALLOWED_HOSTS=$(echo "$CL_APP_URL" | sed -E 's#^[a-z]+://([^/:]+).*#\\1#'); exec npx vite --host 0.0.0.0 --port $PORT --strictPort --base "$CL_APP_PATH/" """)

param("dev_reload",
      description="What a source change does in dev mode: none (the Vite dev server does hot module replacement on its own, the default), restart (restart container) or recreate",
      default="none")
