class AgentRequest < ApplicationRecord
  belongs_to :organization
  belongs_to :user

  # has_many_attached :uploads # ActiveStorage for files (optional)

  enum :status, { pending: 0, provisioning: 1, needs_human_review: 2, deployed: 3, failed: 4, cancelled: 5 }

  validates :title, presence: true, length: { maximum: 200 }
  validates :agent_goal, presence: true

  # convenience to enqueue provision job
  def enqueue_provision!
    AgentProvisionJob.perform_later(self.id)
  end
end
