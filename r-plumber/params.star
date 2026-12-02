param("port", type=INT,
      description="The port the Plumber API is listening on (inside the container)", default=8000)

param("app_name", description="The name for the app", default="Plumber API")

param("app_file", description="The Plumber file to run, relative to the source root, or a directory with a plumber.R or entrypoint.R file", default="plumber.R")

param("health", description="The path used for the health check, it has to return a 200 status. The default is the generated OpenAPI spec; set it to an API path if the app turns the docs off", default="/openapi.json")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="""Rscript plumber_install_deps.R; exec bash plumber_run_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: restart (restart container, the default, Plumber does not reload on its own), none or recreate",
      default="restart")
