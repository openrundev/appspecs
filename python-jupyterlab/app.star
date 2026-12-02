load("proxy.in", "proxy")
load("container.in", "container")

app = ace.app(param.app_name,
              routes=[
                  # The app path is not stripped, Jupyter serves under it (base_url). The Host is
                  # preserved, Jupyter checks the request origin against it
                  ace.proxy("/", proxy.config(container.URL, strip_app=False, preserve_host=True))
              ],
              container=container.config(container.AUTO, port=param.port, health="/api",
                                         volumes=["work:/app/work"],
                                         dev_settings={
                                             "target": "builder",
                                             "command": param.dev_command,
                                             "dir": "/app",
                                             "reload": param.dev_reload,
                                             "env_files": ["requirements.txt", "pyproject.toml", "uv.lock"],
                                             "additional_mounts": ["venv:/app/.venv", "uv-cache:/root/.cache/uv"],
                                         }
                                         ),
              permissions=[
                  ace.permission("proxy.in", "config", [container.URL]),
                  ace.permission("container.in", "config", [container.AUTO], secrets=param.secrets)
              ],
              redirect_bare_path=True
       )
