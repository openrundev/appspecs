load("proxy.in", "proxy")
load("container.in", "container")

# The app path, without the scheme and host: "/myapp", or "" for a domain level app
def app_base_path():
    host_path = ace.config("_app_url", "").split("://", 1)[-1]
    if "/" not in host_path:
        return ""
    return ("/" + host_path.split("/", 1)[1]).rstrip("/")

app = ace.app(param.app_name,
              routes=[
                  # The app path is not stripped, the app is built with it as the base path
                  ace.proxy("/", proxy.config(container.URL, strip_app=False, preserve_host=param.preserve_host))
              ],
              container=container.config(container.AUTO, port=param.port,
                                         cargs={"BASE_PATH": app_base_path(), "OUTPUT_DIR": param.output_dir},
                                         dev_settings={
                                             "target": "builder",
                                             "command": param.dev_command,
                                             "dir": "/app",
                                             "reload": param.dev_reload,
                                             "additional_mounts": ["node-modules:/app/node_modules", "npm-cache:/root/.npm", "pm-cache:/root/.cache"],
                                         }
                                         ),
              # The base path is built into the image, staging and prod differ
              settings={"container": {"separate_stage_prod_images": True}},
              permissions=[
                  ace.permission("proxy.in", "config", [container.URL]),
                  ace.permission("container.in", "config", [container.AUTO], secrets=param.secrets)
              ],
              redirect_bare_path=True,
       )
