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
                  # The app path is not stripped, the Rails app is mounted under it.
                  # The Host is preserved so that generated urls have the requested host
                  ace.proxy("/", proxy.config(container.URL, strip_app=False, preserve_host=param.preserve_host))
              ],
              # The Containerfile of the spec is named, in place of container.AUTO: a Rails
              # app usually has a generated Dockerfile, which listens on another port and
              # does not mount the app under the app path
              container=container.config("Containerfile", port=param.port, health=param.health,
                                         cargs={"RUBY_VERSION": param.ruby_version, "BASE_PATH": app_base_path()},
                                         dev_settings={
                                             "target": "dev",
                                             "command": param.dev_command,
                                             "dir": "/app",
                                             "reload": param.dev_reload,
                                             "env_files": ["Gemfile", "Gemfile.lock", ".ruby-version"],
                                         }),
              permissions=[
                  ace.permission("proxy.in", "config", [container.URL]),
                  ace.permission("container.in", "config", ["Containerfile"], secrets=param.secrets)
              ],
              # The assets are compiled with the app path, so the staging and the
              # production app do not share an image
              settings={"container": {"separate_stage_prod_images": True}},
              redirect_bare_path=True,
       )
