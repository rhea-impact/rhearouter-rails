source "https://rubygems.org"

ruby "3.2.3"

# Core Rails framework
gem "rails", "~> 8.0"

# Database (SQLite for simplicity, can switch to PostgreSQL)
gem "sqlite3", ">= 2.1"

# Web server
gem "puma", ">= 5.0"

# HTTP client for Ollama backend
gem "faraday", "~> 2.7"
gem "faraday-retry", "~> 2.2"

# JSON handling
gem "oj", "~> 3.16"

# Rate limiting
gem "rack-attack", "~> 6.7"

# Environment variables
gem "dotenv-rails", "~> 3.0"

# Background jobs (for async operations)
gem "solid_queue", "~> 1.0"

# Caching (in-memory for rate limiting)
gem "solid_cache", "~> 1.0"

# Reduces boot times through caching
gem "bootsnap", require: false

# CORS (for API)
gem "rack-cors"

# Health checks
gem "health_check", "~> 3.1"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails", "~> 6.4"
  gem "faker", "~> 3.2"
end

group :development do
  gem "web-console"
end

group :test do
  gem "webmock", "~> 3.19"
  gem "simplecov", require: false
end
