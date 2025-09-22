class Agent < ApplicationRecord
  belongs_to :organization
  belongs_to :user
  has_many :agent_versions, dependent: :destroy

  enum :status, { created: 0, deployed: 1, paused: 2, archived: 3 }
  validates :name, presence: true
end