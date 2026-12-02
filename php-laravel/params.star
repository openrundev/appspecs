param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="Laravel App")

param("health", description="The path used for the health check, it has to return a 200 status. Laravel 11 and later have a /up health route", default="/")

param("migrate", type=BOOLEAN, description="Whether to run the database migrations (php artisan migrate --force) when the container starts", default=True)

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header, so that generated urls have the host name the user requested", default=True)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted. The frontend assets are built, and built again when their source changes",
      default="""cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"; composer install --no-interaction --no-progress; if [ -f package.json ]; then sh node_pm.sh install && sh node_pm.sh build && (sh node_pm.sh build --watch > /tmp/assets-watch.log 2>&1 &); fi; export OPENRUN_DEV=1 APP_ENV=local APP_DEBUG=true; exec bash laravel_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: none (the default, PHP reads the changed files on the next request), restart (restart container) or recreate",
      default="none")
