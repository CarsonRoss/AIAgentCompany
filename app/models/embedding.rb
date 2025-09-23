class Embedding < ApplicationRecord
  belongs_to :chunk

  validates :chunk, presence: true

  # helper for setting the embedding vector via pgvector
  def embedding=(array)
    super(array)
  end
end
