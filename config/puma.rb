# Puma configuration file

# Port
port ENV.fetch("PORT") { 3000 }

# Environment
environment ENV.fetch("RAILS_ENV") { "development" }

# Workers (1 for VRAM constraint)
workers ENV.fetch("WEB_CONCURRENCY") { 1 }

# Threads per worker
max_threads_count = ENV.fetch("RAILS_MAX_THREADS") { 5 }
min_threads_count = ENV.fetch("RAILS_MIN_THREADS") { max_threads_count }
threads min_threads_count, max_threads_count

# Preload app
preload_app!

# PID file
pidfile ENV.fetch("PIDFILE") { "tmp/pids/server.pid" }

# Allow puma to be restarted by `bin/rails restart` command
plugin :tmp_restart

# Logging
log_requests true if ENV["RAILS_LOG_TO_STDOUT"] == "true"

# On worker boot
on_worker_boot do
  ActiveRecord::Base.establish_connection if defined?(ActiveRecord)
end

# On restart
on_restart do
  puts "Puma restarting..."
end
