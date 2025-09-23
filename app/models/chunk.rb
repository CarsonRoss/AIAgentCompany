require 'digest'

class Chunk < ApplicationRecord
  belongs_to :document

  validates :text, presence: true
  validates :chunk_hash, presence: true, uniqueness: true

  before_validation :ensure_chunk_hash

  private

  def ensure_chunk_hash
    return if chunk_hash.present?
    self.chunk_hash = Digest::SHA256.hexdigest([document_id, text].join(":")) if text.present?
  end
end
