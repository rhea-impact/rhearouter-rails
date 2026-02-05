module V1
  class ChatController < ApplicationController
    # POST /v1/chat/completions
    def completions
      # Extract parameters
      model = params.require(:model)
      messages = params.require(:messages)
      temperature = params[:temperature] || 0.7
      max_tokens = params[:max_tokens] || 2048

      # Validate messages format
      validate_messages!(messages)

      # Determine if this is a vision request
      has_images = messages.any? { |msg| message_has_images?(msg) }

      # Select appropriate model if not specified
      model = select_model(model, has_images) if model == "auto"

      # Call Ollama service
      result = OllamaService.generate(
        model: model,
        messages: messages,
        temperature: temperature,
        max_tokens: max_tokens
      )

      # Log request
      log_request(model, messages, result)

      # Return OpenAI-compatible response
      render json: format_response(model, result)
    rescue OllamaService::ModelNotFoundError => e
      render json: {
        error: {
          message: e.message,
          type: "invalid_request_error",
          code: 404
        }
      }, status: :not_found
    rescue OllamaService::OllamaConnectionError => e
      render json: {
        error: {
          message: "Ollama backend unavailable: #{e.message}",
          type: "service_unavailable",
          code: 503
        }
      }, status: :service_unavailable
    rescue OllamaService::OllamaTimeoutError => e
      render json: {
        error: {
          message: "Request timed out: #{e.message}",
          type: "timeout",
          code: 504
        }
      }, status: :gateway_timeout
    end

    private

    def validate_messages!(messages)
      unless messages.is_a?(Array) && messages.all? { |m| m.is_a?(Hash) }
        raise ActionController::ParameterMissing, "messages must be an array of message objects"
      end

      messages.each do |msg|
        unless msg["role"] && msg["content"]
          raise ActionController::ParameterMissing, "each message must have 'role' and 'content'"
        end
      end
    end

    def message_has_images?(message)
      content = message["content"]
      return false unless content.is_a?(Array)

      content.any? { |part| part.is_a?(Hash) && part["type"] == "image_url" }
    end

    def select_model(requested_model, has_images)
      if has_images
        ENV.fetch("DEFAULT_VISION_MODEL", "qwen2.5vl:7b")
      elsif requested_model&.include?("reasoning")
        ENV.fetch("REASONING_MODEL", "deepseek-r1:8b")
      else
        ENV.fetch("DEFAULT_TEXT_MODEL", "llama3.1:8b")
      end
    end

    def log_request(model, messages, result)
      Request.create(
        model: model,
        message_count: messages.size,
        prompt_tokens: result[:prompt_tokens],
        completion_tokens: result[:completion_tokens],
        total_tokens: result[:total_tokens],
        duration_ms: result[:duration_ms],
        request_id: request.request_id
      )
    rescue => e
      Rails.logger.error("Failed to log request: #{e.message}")
    end

    def format_response(model, result)
      {
        id: "chatcmpl-#{SecureRandom.uuid}",
        object: "chat.completion",
        created: Time.current.to_i,
        model: model,
        choices: [
          {
            index: 0,
            message: {
              role: "assistant",
              content: result[:content]
            },
            finish_reason: "stop"
          }
        ],
        usage: {
          prompt_tokens: result[:prompt_tokens],
          completion_tokens: result[:completion_tokens],
          total_tokens: result[:total_tokens]
        }
      }
    end
  end
end
