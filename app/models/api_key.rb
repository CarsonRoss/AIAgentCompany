class ApiKey < ApplicationRecord
  belongs_to :organization
  has_many :api_usage_logs, dependent: :destroy

  # transient accessor to return the raw token once at creation time
  attr_accessor :raw_token

  scope :active, -> { where(revoked_at: nil) }
  scope :with_scope, ->(scope) { where("scopes LIKE ?", "%#{scope}%") }

  validates :name, presence: true
  validates :token_digest, presence: true, uniqueness: true

  def self.create_with_token!(organization:, user: nil, name: nil, scopes: [])
    token = SecureRandom.urlsafe_base64(32)
    digest = Digest::SHA256.hexdigest(token)
    api_key = create!(
      organization: organization,
      name: name || "API Key",
      token_digest: digest,
      scopes: Array(scopes).join(",")
    )
    api_key.raw_token = token
    api_key
  end

  def self.authenticate_token(token)
    return nil if token.blank?
    digest = Digest::SHA256.hexdigest(token)
    find_by(token_digest: digest, revoked_at: nil)
  end

  def revoked?
    revoked_at.present?
  end

  def revoke!
    update!(revoked_at: Time.current)
  end

  def scopes_array
    scopes.split(',').map(&:strip)
  end

  def has_scope?(required_scope)
    scopes_array.include?(required_scope.to_s)
  end

  def usage_stats(days: 30)
    logs = api_usage_logs.where(created_at: days.days.ago..)
    {
      total_requests: logs.count,
      unique_ips: logs.distinct.count(:ip_address),
      avg_response_time: logs.average(:response_time_ms)&.round(2),
      error_rate: logs.where.not(response_status: ['200', '201', '204']).count.to_f / logs.count * 100
    }
  end
end
