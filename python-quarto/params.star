param("port", type=INT,
      description="The port the app is served on (inside the container)", default=8080)

param("app_name", description="The name for the app", default="Quarto Site")

param("app_file", description="The document or directory to render, relative to the source root. Default is the whole Quarto project", default="")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="""export PATH=/app/.venv/bin:$PATH; if [ -f uv.lock ]; then uv sync --locked --inexact; else [ -d .venv/bin ] || uv venv .venv; [ -f requirements.txt ] && uv pip install --python /app/.venv/bin/python -q -r requirements.txt; fi; uv pip install --python /app/.venv/bin/python -q jupyter-core nbformat nbclient ipykernel pyyaml; exec sh quarto_preview.sh""")

param("dev_reload",
      description="What a source change does in dev mode: none (quarto preview renders the changed document and reloads the page on its own, the default), restart (restart container) or recreate",
      default="none")
