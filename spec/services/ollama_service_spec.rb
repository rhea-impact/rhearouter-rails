require "rails_helper"

RSpec.describe OllamaService do
  describe ".generate" do
    let(:model) { "llama3.1:8b" }
    let(:messages) { [{ "role" => "user", "content" => "Hello" }] }

    before do
      stub_request(:post, "#{OllamaService::BASE_URL}/api/generate")
        .to_return(
          status: 200,
          body: {
            response: "Hello! How can I help you?",
            model: model
          }.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "generates a completion" do
      result = described_class.generate(
        model: model,
        messages: messages,
        temperature: 0.7,
        max_tokens: 2048
      )

      expect(result).to include(
        content: "Hello! How can I help you?",
        prompt_tokens: be > 0,
        completion_tokens: be > 0,
        total_tokens: be > 0,
        duration_ms: be > 0
      )
    end

    it "sends correct request to Ollama" do
      described_class.generate(
        model: model,
        messages: messages,
        temperature: 0.7,
        max_tokens: 2048
      )

      expect(WebMock).to have_requested(:post, "#{OllamaService::BASE_URL}/api/generate")
        .with do |req|
          body = JSON.parse(req.body)
          expect(body["model"]).to eq(model)
          expect(body["prompt"]).to include("Hello")
          expect(body["options"]["temperature"]).to eq(0.7)
          expect(body["options"]["num_predict"]).to eq(2048)
          true
        end
    end
  end

  describe ".list_models" do
    before do
      stub_request(:get, "#{OllamaService::BASE_URL}/api/tags")
        .to_return(
          status: 200,
          body: {
            models: [
              { name: "llama3.1:8b", modified_at: "2024-01-01T00:00:00Z" },
              { name: "qwen2.5vl:7b", modified_at: "2024-01-02T00:00:00Z" }
            ]
          }.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns list of models" do
      models = described_class.list_models

      expect(models).to be_an(Array)
      expect(models.size).to eq(2)
      expect(models.first[:name]).to eq("llama3.1:8b")
    end
  end

  describe ".health_check" do
    context "when Ollama is available" do
      before do
        stub_request(:get, "#{OllamaService::BASE_URL}/api/tags")
          .to_return(status: 200, body: { models: [] }.to_json)
      end

      it "returns true" do
        expect(described_class.health_check).to be true
      end
    end

    context "when Ollama is unavailable" do
      before do
        stub_request(:get, "#{OllamaService::BASE_URL}/api/tags")
          .to_timeout
      end

      it "returns false" do
        expect(described_class.health_check).to be false
      end
    end
  end
end
