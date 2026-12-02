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
                  # The app path is not stripped, the app is built with it as the http root path
                  ace.proxy("/", proxy.config(container.URL, strip_app=False, preserve_host=param.preserve_host))
              ],
              container=container.config(container.AUTO, port=param.port, health=param.health,
                                         cargs={"JAVA_VERSION": param.java_version, "BASE_PATH": app_base_path()},
                                         dev_settings={
                                             "target": "toolchain",
                                             "command": param.dev_command,
                                             "dir": "/app",
                                             "reload": param.dev_reload,
                                             "additional_mounts": ["m2-cache:/root/.m2", "gradle-home:/root/.gradle"],
                                         }),
              # The root path is built into the image, staging and prod differ
              settings={"container": {"separate_stage_prod_images": True}},
              permissions=[
                  ace.permission("proxy.in", "config", [container.URL]),
                  ace.permission("container.in", "config", [container.AUTO], secrets=param.secrets)
              ],
              redirect_bare_path=True,
       )
