require "securerandom"

class RequestIdMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    # Generate or extract request ID
    request_id = env["HTTP_X_REQUEST_ID"] || SecureRandom.uuid

    # Store in env for use in controllers and logging
    env["rack.request_id"] = request_id

    # Add to Rails request object if available
    if defined?(Rails)
      Thread.current[:request_id] = request_id
    end

    # Call the next middleware
    status, headers, body = @app.call(env)

    # Add request ID to response headers
    headers["X-Request-ID"] = request_id

    [status, headers, body]
  ensure
    # Clean up thread local
    Thread.current[:request_id] = nil if defined?(Rails)
  end
end
