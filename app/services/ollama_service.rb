require "faraday"
require "faraday/retry"

class OllamaService
  class OllamaError < StandardError; end
  class ModelNotFoundError < OllamaError; end
  class OllamaConnectionError < OllamaError; end
  class OllamaTimeoutError < OllamaError; end

  BASE_URL = ENV.fetch("OLLAMA_URL", "http://localhost:11434")
  TIMEOUT = ENV.fetch("OLLAMA_TIMEOUT", 300).to_i
  MAX_RETRIES = ENV.fetch("OLLAMA_MAX_RETRIES", 3).to_i

  class << self
    # Generate completion
    def generate(model:, messages:, temperature: 0.7, max_tokens: 2048)
      start_time = Time.current

      # Convert OpenAI messages to Ollama format
      prompt = MessageTransformer.messages_to_prompt(messages)
      images = MessageTransformer.extract_images(messages)

      # Build request payload
      payload = {
        model: model,
        prompt: prompt,
        options: {
          temperature: temperature,
          num_predict: max_tokens
        }
      }
      payload[:images] = images if images.any?

      # Make request
      response = connection.post("/api/generate") do |req|
        req.body = payload.to_json
      end

      handle_response(response)

      # Parse response
      result = JSON.parse(response.body, symbolize_names: true)

      duration_ms = ((Time.current - start_time) * 1000).to_i

      {
        content: result[:response],
        prompt_tokens: TokenEstimator.estimate(prompt),
        completion_tokens: TokenEstimator.estimate(result[:response]),
        total_tokens: TokenEstimator.estimate(prompt) + TokenEstimator.estimate(result[:response]),
        duration_ms: duration_ms
      }
    rescue Faraday::ConnectionFailed => e
      raise OllamaConnectionError, "Failed to connect to Ollama at #{BASE_URL}: #{e.message}"
    rescue Faraday::TimeoutError => e
      raise OllamaTimeoutError, "Request to Ollama timed out after #{TIMEOUT}s"
    rescue JSON::ParserError => e
      raise OllamaError, "Failed to parse Ollama response: #{e.message}"
    end

    # List available models
    def list_models
      response = connection.get("/api/tags")
      handle_response(response)

      result = JSON.parse(response.body, symbolize_names: true)
      result[:models] || []
    rescue Faraday::ConnectionFailed => e
      raise OllamaConnectionError, "Failed to connect to Ollama: #{e.message}"
    end

    # Get specific model
    def get_model(name)
      models = list_models
      models.find { |m| m[:name] == name }
    end

    # Health check
    def health_check
      response = connection.get("/api/tags")
      response.success?
    rescue
      false
    end

    private

    def connection
      @connection ||= Faraday.new(url: BASE_URL) do |conn|
        conn.request :json
        conn.request :retry,
          max: MAX_RETRIES,
          interval: 1,
          backoff_factor: 2,
          retry_statuses: [500, 503, 504]

        conn.response :raise_error
        conn.adapter Faraday.default_adapter

        conn.options.timeout = TIMEOUT
        conn.options.open_timeout = 10
      end
    end

    def handle_response(response)
      case response.status
      when 404
        raise ModelNotFoundError, "Model not found"
      when 500..599
        raise OllamaError, "Ollama server error: #{response.status}"
      end
    end
  end
end
