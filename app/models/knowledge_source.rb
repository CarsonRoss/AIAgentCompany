class KnowledgeSource < ApplicationRecord
  belongs_to :organization
  belongs_to :agent

  enum :status, { pending: 0, ingesting: 1, ready: 2, failed: 3 }, prefix: true

  validates :source_type, presence: true
  validates :status, presence: true

  scope :for_agent, ->(agent) { where(agent: agent) }
  scope :by_type, ->(type) { where(source_type: type) }

  def mark_ingesting!
    update!(status: :ingesting)
  end

  def mark_ready!(stats = {})
    update!(status: :ready, ingestion_stats: (ingestion_stats || {}).merge(stats))
  end

  def mark_failed!(error: nil)
    update!(status: :failed, ingestion_stats: (ingestion_stats || {}).merge(last_error: error))
  end
end
