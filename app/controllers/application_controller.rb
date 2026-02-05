class ApplicationController < ActionController::API
  include ActionController::Cookies

  # Authentication
  before_action :authenticate_api_key, except: [:health]

  # Error handling
  rescue_from StandardError, with: :handle_standard_error
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActionController::ParameterMissing, with: :handle_parameter_missing

  private

  def authenticate_api_key
    api_key = extract_api_key
    return render_unauthorized unless api_key

    unless valid_api_key?(api_key)
      render_forbidden
    end
  end

  def extract_api_key
    auth_header = request.headers["Authorization"]
    return nil unless auth_header&.start_with?("Bearer ")

    auth_header.split(" ").last
  end

  def valid_api_key?(key)
    allowed_keys = ENV.fetch("API_KEYS", "").split(",")
    allowed_keys.include?(key)
  end

  def render_unauthorized
    render json: {
      error: {
        message: "Missing or invalid Authorization header",
        type: "authentication_error",
        code: 401
      }
    }, status: :unauthorized
  end

  def render_forbidden
    render json: {
      error: {
        message: "Invalid API key",
        type: "authentication_error",
        code: 403
      }
    }, status: :forbidden
  end

  def handle_not_found(exception)
    render json: {
      error: {
        message: exception.message,
        type: "not_found",
        code: 404
      }
    }, status: :not_found
  end

  def handle_parameter_missing(exception)
    render json: {
      error: {
        message: exception.message,
        type: "invalid_request",
        code: 400
      }
    }, status: :bad_request
  end

  def handle_standard_error(exception)
    Rails.logger.error("Unhandled error: #{exception.class} - #{exception.message}")
    Rails.logger.error(exception.backtrace.join("\n"))

    render json: {
      error: {
        message: "Internal server error",
        type: "server_error",
        code: 500
      }
    }, status: :internal_server_error
  end
end
