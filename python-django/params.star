param("port", type=INT,
      description="The port the app is listening on (inside the container)", default=8000)

param("app_name", description="The name for the app", default="Django App")

param("health", description="The path used for the health check, it has to return a 200 status", default="/")

param("migrate", type=BOOLEAN, description="Whether to run the database migrations (manage.py migrate) when the container starts", default=True)

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run with the app source mounted",
      default="""export PATH=/app/.venv/bin:$PATH; if [ -f uv.lock ]; then uv sync --locked --inexact; else [ -d .venv/bin ] || uv venv .venv; [ -f requirements.txt ] && uv pip install --python /app/.venv/bin/python -q -r requirements.txt; fi; uv pip install --python /app/.venv/bin/python -q whitenoise; export OPENRUN_DEV=1; case "${migrate:-true}" in [Tt]rue|1|yes) python openrun_django.py migrate --noinput;; esac; exec python openrun_django.py runserver 0.0.0.0:$PORT""")

param("dev_reload",
      description="What a source change does in dev mode: none (the Django runserver autoreloader reloads on its own, the default), restart (restart container) or recreate",
      default="none")
