class Document < ApplicationRecord
  belongs_to :knowledge_source

  enum :status, { pending: 0, ingesting: 1, ready: 2, failed: 3 }, prefix: true

  validates :filename, :content_type, :blob_ref, presence: true

  def mark_ingesting!
    update!(status: :ingesting)
  end

  def mark_ready!
    update!(status: :ready)
  end

  def mark_failed!
    update!(status: :failed)
  end
end
