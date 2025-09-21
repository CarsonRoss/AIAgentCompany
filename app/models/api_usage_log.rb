class ApiUsageLog < ApplicationRecord
  belongs_to :api_key
  belongs_to :organization

  validates :request_method, presence: true
  validates :request_path, presence: true
  validates :response_status, presence: true

  scope :recent, -> { where(created_at: 24.hours.ago..) }
  scope :by_organization, ->(org) { where(organization: org) }
  scope :by_api_key, ->(key) { where(api_key: key) }

  def self.log_request!(api_key:, request:, response:, response_time_ms: nil)
    create!(
      api_key: api_key,
      organization: api_key.organization,
      request_method: request.request_method,
      request_path: request.path,
      response_status: response.status.to_s,
      response_time_ms: response_time_ms,
      user_agent: request.user_agent,
      ip_address: request.remote_ip,
      request_params: request.params.except('controller', 'action').to_json,
      response_body_preview: response.body.to_s[0...500] # First 500 chars only
    )
  end
end
