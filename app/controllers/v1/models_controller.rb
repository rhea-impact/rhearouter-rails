module V1
  class ModelsController < ApplicationController
    # GET /v1/models
    def index
      models = OllamaService.list_models

      render json: {
        object: "list",
        data: models.map { |model| format_model(model) }
      }
    rescue => e
      render json: {
        error: {
          message: "Failed to list models: #{e.message}",
          type: "service_error",
          code: 500
        }
      }, status: :internal_server_error
    end

    # GET /v1/models/:id
    def show
      model_name = params[:id]
      model = OllamaService.get_model(model_name)

      if model
        render json: format_model(model)
      else
        render json: {
          error: {
            message: "Model '#{model_name}' not found",
            type: "not_found",
            code: 404
          }
        }, status: :not_found
      end
    end

    private

    def format_model(model)
      {
        id: model[:name],
        object: "model",
        created: model[:modified_at]&.to_i || Time.current.to_i,
        owned_by: "local",
        permission: [],
        root: model[:name],
        parent: nil
      }
    end
  end
end
