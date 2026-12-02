"""WSGI entry point used by the OpenRun python-flask spec.

The app is located the way the flask command does it: the FLASK_APP env if
it is set (module, module:app or module:factory), else app.py or wsgi.py,
with an app or application object or a create_app/make_app factory. It is
then served with gunicorn.
"""
import os

from flask.cli import ScriptInfo

# ScriptInfo does not read FLASK_APP on its own, the flask command passes it in
_flask_app = ScriptInfo(app_import_path=os.environ.get("FLASK_APP") or None).load_app()


def app_path_prefix(app, prefix):
    """The OpenRun proxy does not strip the app path (/myapp). Move it from
    PATH_INFO to SCRIPT_NAME, so that url_for(), redirects and static urls
    include it. A request without the prefix is passed on as it is: a custom
    app.star may strip the path, or call the container directly.

    A request for the app path without a trailing slash is served as the root
    url. Werkzeug would answer an empty PATH_INFO with a redirect to /myapp/.
    """
    def wrapper(environ, start_response):
        path = environ.get("PATH_INFO", "")
        if prefix and (path == prefix or path.startswith(prefix + "/")):
            environ["SCRIPT_NAME"] = environ.get("SCRIPT_NAME", "") + prefix
            path = path[len(prefix):]
        environ["PATH_INFO"] = path or "/"
        return app(environ, start_response)
    return wrapper


application = app_path_prefix(_flask_app, os.environ.get("CL_APP_PATH", "").rstrip("/"))
