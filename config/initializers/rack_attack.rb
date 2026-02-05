# Rack::Attack configuration for rate limiting

class Rack::Attack
  # Throttle configuration

  # Global rate limit: 60 requests per minute
  throttle("req/ip", limit: 60, period: 1.minute) do |req|
    req.ip unless req.path.start_with?("/health")
  end

  # Per-client rate limit: 20 requests per minute
  throttle("req/api-key", limit: 20, period: 1.minute) do |req|
    # Extract API key from Authorization header
    if req.env["HTTP_AUTHORIZATION"]&.start_with?("Bearer ")
      req.env["HTTP_AUTHORIZATION"].split(" ").last
    end
  end

  # Custom response for throttled requests
  self.throttled_responder = lambda do |req|
    retry_after = (req.env["rack.attack.match_data"] || {})[:period]

    [
      429,
      {
        "Content-Type" => "application/json",
        "Retry-After" => retry_after.to_s,
        "X-RateLimit-Limit" => req.env["rack.attack.match_data"][:limit].to_s,
        "X-RateLimit-Remaining" => "0"
      },
      [{
        error: {
          message: "Rate limit exceeded. Please try again later.",
          type: "rate_limit_exceeded",
          code: 429
        }
      }.to_json]
    ]
  end
end
