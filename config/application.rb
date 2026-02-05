require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"

# Require the gems listed in Gemfile
Bundler.require(*Rails.groups)

module RheaRouter
  class Application < Rails::Application
    # Initialize configuration defaults for Rails 8.0
    config.load_defaults 8.0

    # API-only application
    config.api_only = true

    # Middleware configuration
    config.middleware.use ActionDispatch::Cookies
    config.middleware.use ActionDispatch::Session::CookieStore

    # Custom middleware
    config.middleware.use "VramFlowValveMiddleware"
    config.middleware.use "RequestIdMiddleware"

    # Rack::Attack for rate limiting
    config.middleware.use Rack::Attack

    # CORS configuration
    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins "*" # Configure based on your needs
        resource "*",
          headers: :any,
          methods: [:get, :post, :options]
      end
    end

    # Logging
    config.log_level = :info
    config.log_formatter = Logger::Formatter.new

    # Time zone
    config.time_zone = "UTC"
  end
end
