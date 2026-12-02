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
                  ace.proxy("/", proxy.config(container.URL, strip_app=True))
              ],
              container=container.config(
                  container.AUTO, port=param.port, health="/ping",
                  cargs={"API_URL": ace.config("_app_url", ""), "FRONTEND_PATH": app_base_path()}
              ),
              settings={"container": {"separate_stage_prod_images": True}},
              permissions=[
                  ace.permission("proxy.in", "config", [container.URL]),
                  ace.permission("container.in", "config", [container.AUTO], secrets=param.secrets)
              ]
       )
