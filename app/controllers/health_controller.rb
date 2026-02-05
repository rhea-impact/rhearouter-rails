class HealthController < ApplicationController
  skip_before_action :verify_authenticity_token

  # GET /health
  def index
    render json: {
      status: "ok",
      timestamp: Time.current.iso8601,
      version: "1.0.0"
    }
  end

  # GET /health/live
  def live
    # Liveness probe - is the app running?
    render json: { status: "ok" }
  end

  # GET /health/ready
  def ready
    # Readiness probe - is the app ready to serve traffic?
    checks = {
      database: check_database,
      ollama: check_ollama
    }

    all_healthy = checks.values.all?

    render json: {
      status: all_healthy ? "ok" : "degraded",
      checks: checks
    }, status: all_healthy ? :ok : :service_unavailable
  end

  private

  def check_database
    ActiveRecord::Base.connection.execute("SELECT 1")
    { status: "ok" }
  rescue => e
    { status: "error", message: e.message }
  end

  def check_ollama
    OllamaService.health_check
    { status: "ok" }
  rescue => e
    { status: "error", message: e.message }
  end
end
