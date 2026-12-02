param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8000)

param("app_name", description="The name for the app", default="FastAPI App")

param("health", description="The path used for the health check, it has to return a 200 status. The default is the generated API docs page; set it to another path if the app turns the docs off", default="/docs")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run with the app source mounted",
      default="""export PATH=/app/.venv/bin:$PATH; if [ -f uv.lock ]; then uv sync --locked --inexact; else [ -d .venv/bin ] || uv venv .venv; [ -f requirements.txt ] && uv pip install --python /app/.venv/bin/python -q -r requirements.txt; fi; uv pip install --python /app/.venv/bin/python -q 'fastapi[standard]'; OPENRUN_DEV=1 exec bash fastapi_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: none (uvicorn --reload reloads on its own, the default), restart (restart container) or recreate",
      default="none")
