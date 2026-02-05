require "rails_helper"

RSpec.describe V1::ChatController, type: :controller do
  let(:valid_api_key) { "test-api-key" }

  before do
    ENV["API_KEYS"] = valid_api_key
  end

  describe "POST #completions" do
    let(:valid_params) do
      {
        model: "llama3.1:8b",
        messages: [
          { role: "user", content: "Hello" }
        ]
      }
    end

    let(:ollama_response) do
      {
        content: "Hello! How can I help you?",
        prompt_tokens: 5,
        completion_tokens: 10,
        total_tokens: 15,
        duration_ms: 1000
      }
    end

    before do
      allow(OllamaService).to receive(:generate).and_return(ollama_response)
      request.headers["Authorization"] = "Bearer #{valid_api_key}"
    end

    it "returns successful response" do
      post :completions, params: valid_params, format: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      expect(json["object"]).to eq("chat.completion")
      expect(json["model"]).to eq("llama3.1:8b")
      expect(json["choices"]).to be_an(Array)
      expect(json["choices"].first["message"]["content"]).to eq("Hello! How can I help you?")
      expect(json["usage"]["total_tokens"]).to eq(15)
    end

    it "calls OllamaService with correct parameters" do
      post :completions, params: valid_params, format: :json

      expect(OllamaService).to have_received(:generate).with(
        hash_including(
          model: "llama3.1:8b",
          messages: [{ "role" => "user", "content" => "Hello" }]
        )
      )
    end

    context "without API key" do
      before do
        request.headers["Authorization"] = nil
      end

      it "returns unauthorized" do
        post :completions, params: valid_params, format: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]["code"]).to eq(401)
      end
    end

    context "with invalid API key" do
      before do
        request.headers["Authorization"] = "Bearer invalid-key"
      end

      it "returns forbidden" do
        post :completions, params: valid_params, format: :json

        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)
        expect(json["error"]["code"]).to eq(403)
      end
    end

    context "when Ollama is unavailable" do
      before do
        allow(OllamaService).to receive(:generate)
          .and_raise(OllamaService::OllamaConnectionError, "Connection failed")
      end

      it "returns service unavailable" do
        post :completions, params: valid_params, format: :json

        expect(response).to have_http_status(:service_unavailable)
        json = JSON.parse(response.body)
        expect(json["error"]["code"]).to eq(503)
      end
    end

    context "when model not found" do
      before do
        allow(OllamaService).to receive(:generate)
          .and_raise(OllamaService::ModelNotFoundError, "Model not found")
      end

      it "returns not found" do
        post :completions, params: valid_params, format: :json

        expect(response).to have_http_status(:not_found)
        json = JSON.parse(response.body)
        expect(json["error"]["code"]).to eq(404)
      end
    end
  end
end
