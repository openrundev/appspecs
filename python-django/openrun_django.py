"""OpenRun entry point for Django apps.

Runs a Django project behind OpenRun without changes to the project settings.
It is used in place of manage.py and of the project's wsgi module:

    python openrun_django.py <manage.py command> [args]
    gunicorn openrun_django:application

After the project settings are loaded, these are adjusted:

  ALLOWED_HOSTS, CSRF_TRUSTED_ORIGINS   the app's host and origin (CL_APP_URL env) are added
  SECURE_PROXY_SSL_HEADER,              set, if unset, so that Django sees the
  USE_X_FORWARDED_HOST                  original scheme and host. The container is
                                        reachable only through OpenRun
  FORCE_SCRIPT_NAME                     set to the app path (CL_APP_PATH env) if unset,
                                        so generated urls work for a path level app
  STATIC_URL, MEDIA_URL                 get the app path as prefix, also when they
                                        are root relative (/static/)
  STATIC_ROOT                           defaults to /app/staticfiles if unset
  MIDDLEWARE                            WhiteNoise is added to serve the static files,
                                        unless the project already uses it
"""

import os
import re
import sys
from urllib.parse import urlparse

WHITENOISE = "whitenoise.middleware.WhiteNoiseMiddleware"
SECURITY = "django.middleware.security.SecurityMiddleware"


def settings_module():
    module = os.environ.get("DJANGO_SETTINGS_MODULE")
    if module:
        return module
    try:
        with open("manage.py") as f:
            source = f.read()
    except OSError:
        source = ""
    match = re.search(r"""DJANGO_SETTINGS_MODULE['"]\s*,\s*['"]([\w.]+)['"]""", source)
    if not match:
        sys.exit("Could not find the Django settings module in manage.py, set the DJANGO_SETTINGS_MODULE param")
    return match.group(1)


def configure():
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", settings_module())
    sys.path.insert(0, os.getcwd())

    from django.conf import settings

    hosts = list(settings.ALLOWED_HOSTS)  # this loads the project settings
    app_url = urlparse(os.environ.get("CL_APP_URL", ""))
    app_path = os.environ.get("CL_APP_PATH", "")
    dev = os.environ.get("OPENRUN_DEV") == "1"

    if "*" not in hosts:
        # 127.0.0.1 is for the health check
        for host in (app_url.hostname, "127.0.0.1", "localhost"):
            if host and host not in hosts:
                hosts.append(host)
    settings.ALLOWED_HOSTS = hosts

    if app_url.scheme and app_url.netloc:
        origins = list(getattr(settings, "CSRF_TRUSTED_ORIGINS", []))
        origin = "%s://%s" % (app_url.scheme, app_url.netloc)
        if origin not in origins:
            origins.append(origin)
        settings.CSRF_TRUSTED_ORIGINS = origins

    if not getattr(settings, "SECURE_PROXY_SSL_HEADER", None):
        settings.SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
    settings.USE_X_FORWARDED_HOST = True

    if app_path and not getattr(settings, "FORCE_SCRIPT_NAME", None):
        settings.FORCE_SCRIPT_NAME = app_path
    if settings.FORCE_SCRIPT_NAME:
        # A relative STATIC_URL/MEDIA_URL is resolved against the script prefix
        # when it is first read, and the result is kept. Django sets the
        # prefix per request, so resolve the urls now with the prefix set
        from django.urls import set_script_prefix

        prefix = settings.FORCE_SCRIPT_NAME.rstrip("/")
        set_script_prefix(settings.FORCE_SCRIPT_NAME)
        for name in ("STATIC_URL", "MEDIA_URL"):
            url = getattr(settings, name, None)
            # Django does not add the prefix to a root relative url like
            # /static/, which would then point outside the app path
            if (url and url.startswith("/") and not url.startswith("//")
                    and not (url + "/").startswith(prefix + "/")):
                setattr(settings, name, prefix + url)

    if "django.contrib.staticfiles" in settings.INSTALLED_APPS:
        if not getattr(settings, "STATIC_ROOT", None):
            settings.STATIC_ROOT = os.path.join(os.getcwd(), "staticfiles")
        middleware = list(settings.MIDDLEWARE)
        if WHITENOISE not in middleware:
            try:
                import whitenoise  # noqa: F401
            except ImportError:
                print("whitenoise is not installed, static files are not served", file=sys.stderr)
            else:
                # WhiteNoise has to be right after the security middleware
                index = middleware.index(SECURITY) + 1 if SECURITY in middleware else 0
                middleware.insert(index, WHITENOISE)
                settings.MIDDLEWARE = middleware
        if dev:
            # Serve the files from the app directories, without collectstatic
            settings.WHITENOISE_USE_FINDERS = True
            settings.WHITENOISE_AUTOREFRESH = True
    return settings


def main(argv):
    settings = configure()
    if (len(argv) > 1 and argv[1] == "runserver" and "--nostatic" not in argv
            and "django.contrib.staticfiles" in settings.INSTALLED_APPS
            and WHITENOISE in settings.MIDDLEWARE):
        # WhiteNoise serves the static files, also for a path level app
        argv = argv + ["--nostatic"]

    from django.core.management import execute_from_command_line

    execute_from_command_line(argv)


def health_check_host(app):
    """Lets the health check through the ALLOWED_HOSTS validation.

    The health probes go to the container directly, not through the OpenRun
    proxy. On Kubernetes their Host is the pod IP or the Service name, which
    is not in ALLOWED_HOSTS. A request for the health path which did not come
    through the proxy (it has no X-Forwarded headers) gets an allowed Host.
    """
    health = (os.environ.get("health") or "/").split("?")[0]

    def wrapper(environ, start_response):
        if (environ.get("PATH_INFO") == health and "HTTP_X_FORWARDED_HOST" not in environ
                and "HTTP_X_FORWARDED_FOR" not in environ):
            environ["HTTP_HOST"] = "localhost"
        return app(environ, start_response)

    return wrapper


if __name__ == "__main__":
    main(sys.argv)
else:
    configure()
    from django.core.wsgi import get_wsgi_application

    application = health_check_host(get_wsgi_application())
