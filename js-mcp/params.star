param("port", type=INT,
      description="The port the MCP server is listening on (inside the container)", default=8000)

param("app_name", description="The name for the app", default="MCP Server")

param("command", description="The command which starts the MCP server. Default is the start script of package.json, else the bin or main file", default="")

param("transport", description="The transport the server speaks: stdio (the default, it is bridged to Streamable HTTP at /mcp) or http (the server listens on the PORT env itself)", default="stdio")

param("preserve_host", type=BOOLEAN, description="Whether to preserve the original Host header", default=False)

param("secrets", description="The secrets which are allowed to be passed to the container, e.g. [[\"regex:.*\"]] for all secrets. Setting this declares secret access, which needs the app to be approved", type=LIST, default=[])

param("dev_command",
      description="The command used to start the app in dev mode, run in the builder stage with the app source mounted",
      default="sh node_pm.sh install && sh node_pm.sh build && exec sh mcp_cmd.sh")

param("dev_reload",
      description="What a source change does in dev mode: restart (restart container, the default, the server is built and started again), none or recreate",
      default="restart")
