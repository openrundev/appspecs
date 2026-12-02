param("port", type=INT,
      description="The port the MCP server is listening on (inside the container)", default=8000)

param("app_name", description="The name for the app", default="MCP Server")

param("app_file", description="The Python file which runs the MCP server, relative to the source root", default="server.py")

param("command", description="The command which starts the MCP server. Default is python <app_file>", default="")

param("transport", description="The transport the server speaks: stdio (the default, it is bridged to Streamable HTTP at /mcp) or http (the server listens on the PORT env itself)", default="stdio")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run with the app source mounted",
      default="""export PATH=/app/.venv/bin:/opt/uv-tools/bin:$PATH; if [ -f uv.lock ]; then uv sync --locked; else [ -d .venv/bin ] || uv venv .venv; if [ -f requirements.txt ]; then uv pip install --python /app/.venv/bin/python -q -r requirements.txt; fi; if [ -f pyproject.toml ]; then uv pip install --python /app/.venv/bin/python -q -e .; fi; fi; exec bash mcp_cmd.sh""")

param("dev_reload",
      description="What a source change does in dev mode: restart (restart container, the default), none or recreate",
      default="restart")
