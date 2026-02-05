class Request < ApplicationRecord
  # Validations
  validates :model, presence: true
  validates :request_id, presence: true, uniqueness: true

  # Scopes
  scope :recent, -> { where("created_at >= ?", 24.hours.ago) }
  scope :by_model, ->(model) { where(model: model) }
  scope :successful, -> { where(error_type: nil) }
  scope :failed, -> { where.not(error_type: nil) }

  # Analytics methods
  def self.usage_stats(period: 7.days)
    where("created_at >= ?", period.ago)
      .group(:model)
      .select("model, COUNT(*) as request_count, AVG(duration_ms) as avg_duration, SUM(total_tokens) as total_tokens")
  end

  def self.error_rate(period: 1.hour)
    total = where("created_at >= ?", period.ago).count
    errors = failed.where("created_at >= ?", period.ago).count

    return 0 if total.zero?
    (errors.to_f / total * 100).round(2)
  end
end
