class DocumentIngestJob < ApplicationJob
  queue_as :ingestion

  # upload_signed_id is ActiveStorage signed id; agent_id associates indexing to agent
  def perform(agent_id, upload_signed_id)
    agent = Agent.find(agent_id)
    blob = ActiveStorage::Blob.find_signed(upload_signed_id)
    file = Tempfile.new(['doc', File.extname(blob.filename.to_s)])
    file.binmode
    file.write(blob.download)
    file.rewind

    # 1) extract text (pdf, docx, txt) -> use a library or external service
    text = DocumentTextExtractor.extract(file.path)

    # 2) chunk -> embed -> push to vector DB namespace for agent
    chunks = TextChunker.chunk(text)
    chunks.each do |chunk|
      # call embedding provider
      vector_id = EmbeddingService.create_embedding(chunk)
      # store reference in DB...
    end
  ensure
    file&.close
    file&.unlink
  end
end
