require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Eager load code on boot for better performance
  config.eager_load = true

  # Full error reports are disabled
  config.consider_all_requests_local = false

  # Enable server timing
  config.server_timing = false

  # Enable caching
  config.cache_store = :memory_store

  # Disable serving static files from the `/public` folder
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  # Log level
  config.log_level = ENV.fetch("LOG_LEVEL", "info")

  # Use a different logger for distributed setups
  config.log_tags = [:request_id]

  # Use a real queuing backend for Active Job
  config.active_job.queue_adapter = :solid_queue

  # Do not dump schema after migrations
  config.active_record.dump_schema_after_migration = false

  # Enable DNS rebinding protection
  config.hosts << "dsthink.tail813f4e.ts.net"
  config.hosts << /.*\.ts\.net\z/
end
