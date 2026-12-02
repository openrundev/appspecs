param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=3000)

param("app_name", description="The name for the app", default="Rails App")

param("ruby_version", description="The Ruby version to use, it has to satisfy the version the Gemfile asks for", default="3.4")

param("health", description="The path used for the health check, relative to the app path. It has to return a 200 status. Rails 7.1 and later have a /up health route", default="/up")

param("migrate", type=BOOLEAN, description="Whether to prepare the database (rails db:prepare, which creates it or runs the pending migrations) when the container starts", default=True)

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header, so that generated urls have the host name the user requested", default=True)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the dev stage with the app source mounted",
      default="bundle check >/dev/null 2>&1 || bundle install; exec bash rails_cmd.sh")

param("dev_reload",
      description="What a source change does in dev mode: none (Rails reloads changed code on the next request, the default), restart (restart container) or recreate",
      default="none")
