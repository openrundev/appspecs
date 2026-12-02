#!/usr/bin/env bash
# Runs a Plumber API. app_file is the Plumber file, or a directory with a
# plumber.R or entrypoint.R file.
set -euo pipefail

exec Rscript -e '
app_file <- Sys.getenv("app_file", "plumber.R")
# For an app installed on a path, the app path is the server url in the
# generated OpenAPI spec, so that requests from the API docs page go to the app
app_path <- Sys.getenv("CL_APP_PATH", "")
if (nzchar(app_path)) options(plumber.apiURL = app_path)
pr <- if (dir.exists(app_file)) plumber::plumb(dir = app_file) else plumber::plumb(app_file)
pr$run(host = "0.0.0.0", port = as.integer(Sys.getenv("PORT", "8000")))
'
