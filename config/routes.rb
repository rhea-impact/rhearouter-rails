Rails.application.routes.draw do
  # Health check endpoints
  get "health", to: "health#index"
  get "health/live", to: "health#live"
  get "health/ready", to: "health#ready"

  # API v1 routes
  namespace :v1 do
    # OpenAI-compatible endpoints
    post "chat/completions", to: "chat#completions"
    get "models", to: "models#index"
    get "models/:id", to: "models#show"
  end

  # Status and metrics
  get "status", to: "status#index"

  # Analytics (optional, for future)
  namespace :analytics do
    get "usage", to: "analytics#usage"
    get "models", to: "analytics#models"
  end
end
