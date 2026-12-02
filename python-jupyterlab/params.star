param("port", type=INT,
      description="The port JupyterLab is listening on (inside the container)", default=8888)

param("app_name", description="The name for the app", default="JupyterLab")

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run with the app source mounted",
      default="""export PATH=/app/.venv/bin:$PATH; if [ -f uv.lock ]; then uv sync --locked --inexact; else [ -d .venv/bin ] || uv venv .venv; [ -f requirements.txt ] && uv pip install --python /app/.venv/bin/python -q -r requirements.txt; fi; uv pip install --python /app/.venv/bin/python -q jupyterlab; exec bash jupyterlab_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: none (the default, JupyterLab reads the files as they are opened), restart (restart container) or recreate",
      default="none")
