class TokenEstimator
  # Simple token estimation based on character count
  # More accurate estimation would require a tokenizer library
  CHARS_PER_TOKEN = 4

  class << self
    def estimate(text)
      return 0 if text.nil? || text.empty?

      # Count characters and divide by average chars per token
      (text.length.to_f / CHARS_PER_TOKEN).ceil
    end
  end
end
