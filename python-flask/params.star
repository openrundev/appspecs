param("port", type=INT,
      description="The port the flask app is listening on (inside the container)", default=5000)

param("app_name", description="The name for the app", default="Flask App")

param("health", description="The path used for the health check, it has to return a 200 status. It is relative to the app path", default="/")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run with the app source mounted",
      default="""export PATH=/app/.venv/bin:$PATH; if [ -f uv.lock ]; then uv sync --locked; elif [ -f requirements.txt ]; then [ -d .venv ] || uv venv .venv; uv pip install --python /app/.venv/bin/python -q -r requirements.txt; fi; uv pip install --python /app/.venv/bin/python -q gunicorn; export OPENRUN_DEV=1 FLASK_DEBUG=1; exec bash flask_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: none (gunicorn --reload reloads on its own, the default), restart (restart container) or recreate",
      default="none")
