require "json"

class VramFlowValveMiddleware
  # Semaphore-based slot management for VRAM constraints
  # 1 vision slot, 2 text slots by default

  VISION_SLOTS = ENV.fetch("VISION_SLOTS", 1).to_i
  TEXT_SLOTS = ENV.fetch("TEXT_SLOTS", 2).to_i

  # Vision model patterns
  VISION_PATTERNS = %w[vl llava minicpm-v vision qwen2.5vl].freeze

  def initialize(app)
    @app = app
    @vision_semaphore = Mutex.new
    @text_semaphore = Mutex.new
    @vision_count = 0
    @text_count = 0
  end

  def call(env)
    # Determine if this is a vision request
    is_vision = vision_request?(env)

    # Acquire appropriate slot
    acquire_slot(is_vision)

    begin
      # Process request
      @app.call(env)
    ensure
      # Always release slot
      release_slot(is_vision)
    end
  end

  private

  def vision_request?(env)
    # Check if request body contains vision model or images
    return false unless env["REQUEST_METHOD"] == "POST"

    # Read body if present
    body = read_body(env)
    return false unless body

    begin
      data = JSON.parse(body)

      # Check model name
      model = data["model"]
      return true if model && VISION_PATTERNS.any? { |pattern| model.include?(pattern) }

      # Check for images in messages
      messages = data["messages"]
      return false unless messages.is_a?(Array)

      messages.any? do |msg|
        content = msg["content"]
        content.is_a?(Array) && content.any? { |part| part.is_a?(Hash) && part["type"] == "image_url" }
      end
    rescue JSON::ParserError
      false
    end
  end

  def read_body(env)
    input = env["rack.input"]
    return nil unless input

    body = input.read
    input.rewind
    body
  end

  def acquire_slot(is_vision)
    if is_vision
      @vision_semaphore.synchronize do
        sleep 0.1 while @vision_count >= VISION_SLOTS
        @vision_count += 1
      end
    else
      @text_semaphore.synchronize do
        sleep 0.1 while @text_count >= TEXT_SLOTS
        @text_count += 1
      end
    end
  end

  def release_slot(is_vision)
    if is_vision
      @vision_semaphore.synchronize do
        @text_count = [@vision_count - 1, 0].max
      end
    else
      @text_semaphore.synchronize do
        @text_count = [@text_count - 1, 0].max
      end
    end
  end
end
