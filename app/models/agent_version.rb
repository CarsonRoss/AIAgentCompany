class AgentVersion < ApplicationRecord
  belongs_to :agent

  validates :version_number, presence: true
end
