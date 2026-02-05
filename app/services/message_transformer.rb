require "base64"

class MessageTransformer
  class << self
    # Convert OpenAI messages array to Ollama prompt string
    def messages_to_prompt(messages)
      messages.map do |message|
        role = message["role"]
        content = extract_text_content(message["content"])

        case role
        when "system"
          "System: #{content}"
        when "user"
          "User: #{content}"
        when "assistant"
          "Assistant: #{content}"
        else
          content
        end
      end.join("\n\n")
    end

    # Extract images from messages
    def extract_images(messages)
      images = []

      messages.each do |message|
        content = message["content"]
        next unless content.is_a?(Array)

        content.each do |part|
          if part.is_a?(Hash) && part["type"] == "image_url"
            image_data = extract_image_data(part["image_url"]["url"])
            images << image_data if image_data
          end
        end
      end

      images
    end

    private

    def extract_text_content(content)
      if content.is_a?(String)
        content
      elsif content.is_a?(Array)
        # Extract text from multimodal content
        content.select { |part| part.is_a?(Hash) && part["type"] == "text" }
               .map { |part| part["text"] }
               .join(" ")
      else
        content.to_s
      end
    end

    def extract_image_data(url)
      # Handle data URLs (data:image/jpeg;base64,...)
      if url.start_with?("data:")
        match = url.match(/^data:image\/\w+;base64,(.+)$/)
        return match[1] if match

        Rails.logger.warn("Invalid data URL format: #{url[0..50]}...")
        nil
      elsif url.start_with?("http://") || url.start_with?("https://")
        # Download and encode external images
        download_and_encode_image(url)
      else
        Rails.logger.warn("Unsupported image URL format: #{url}")
        nil
      end
    rescue => e
      Rails.logger.error("Failed to extract image data: #{e.message}")
      nil
    end

    def download_and_encode_image(url)
      # This would require additional HTTP client setup
      # For now, we'll just log a warning
      Rails.logger.warn("External image URLs not yet supported: #{url}")
      nil
    end
  end
end
