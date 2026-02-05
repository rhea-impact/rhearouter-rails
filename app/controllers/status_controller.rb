class StatusController < ApplicationController
  skip_before_action :authenticate_api_key

  # GET /status
  def index
    models = OllamaService.list_models rescue []
    recent_requests = Request.recent.count
    error_rate = Request.error_rate(period: 1.hour)

    render json: {
      status: "operational",
      version: "1.0.0",
      timestamp: Time.current.iso8601,
      ollama: {
        connected: OllamaService.health_check,
        models_available: models.size
      },
      stats: {
        requests_24h: recent_requests,
        error_rate_1h: "#{error_rate}%"
      },
      models: models.map { |m| m[:name] }
    }
  end
end
