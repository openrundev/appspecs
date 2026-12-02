param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="PHP App")

param("document_root", description="The directory which is served, relative to the source root. Default is public (or web) if that directory exists, else the source root", default="")

param("health", description="The path used for the health check, it has to return a 200 status", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header, so that the app sees the host name the user requested", default=True)

param("strip_app", type=BOOLEAN,
      description="Whether to strip the OpenRun app path before proxying. Disable for apps which are configured to serve under the app path themselves",
      default=True)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="""cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"; if [ -f composer.json ]; then composer install --no-interaction --no-progress; fi; exec bash php_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: none (the default, PHP reads the changed files on the next request), restart (restart container) or recreate",
      default="none")
