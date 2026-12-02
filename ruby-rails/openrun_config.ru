# Rack config used by the OpenRun ruby-rails spec. It mounts the Rails app
# under the OpenRun app path (CL_APP_PATH env), so that routing and the
# generated urls work for an app installed on a path. For a domain level app
# the app path is empty and the app is mounted at the root.
require_relative "config/environment"

map(ENV["CL_APP_PATH"].to_s.empty? ? "/" : ENV["CL_APP_PATH"]) do
  run Rails.application
end
Rails.application.load_server
