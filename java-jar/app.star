load("proxy.in", "proxy")
load("container.in", "container")

app = ace.app(param.app_name,
              routes=[
                  ace.proxy("/", proxy.config(container.URL, preserve_host=param.preserve_host, strip_app=param.strip_app))
              ],
              container=container.config(container.AUTO, port=param.port, health=param.health,
                                         cargs={"JAVA_VERSION": param.java_version},
                                         dev_settings={
                                             "target": "run",
                                             "command": param.dev_command,
                                             "dir": "/app",
                                             "reload": param.dev_reload,
                                         }),
              permissions=[
                  ace.permission("proxy.in", "config", [container.URL]),
                  ace.permission("container.in", "config", [container.AUTO], secrets=param.secrets)
              ]
       )
