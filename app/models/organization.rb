class Organization < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :api_keys, dependent: :destroy
  has_many :agent_requests, dependent: :destroy
  has_many :agents, dependent: :destroy

  validates :name, presence: true

  # Get the primary API key for this organization
  def primary_api_key
    api_keys.active.first
  end

  # Create a primary API key if none exists
  def ensure_primary_api_key!
    return primary_api_key if primary_api_key.present?
    
    ApiKey.create_with_token!(
      organization: self,
      name: "Primary API Key",
      scopes: ["read", "write"]
    )
  end
end
