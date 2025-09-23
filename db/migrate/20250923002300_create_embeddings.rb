class CreateEmbeddings < ActiveRecord::Migration[8.0]
  def change
    unless table_exists?(:embeddings)
      create_table :embeddings do |t|
        t.references :chunk, null: false, foreign_key: true
        t.string :vector_reference
        t.timestamps
      end
    end

    # Use raw SQL to ensure dimensioned vector column
    unless column_exists?(:embeddings, :embedding)
      execute "ALTER TABLE embeddings ADD COLUMN embedding vector(1536)"
    end

    add_index :embeddings, :vector_reference, if_not_exists: true
    add_index :embeddings, :chunk_id, unique: true, if_not_exists: true
    # ANN index: choose ivfflat; requires setting lists. Safe default 100
    execute <<~SQL
      CREATE INDEX IF NOT EXISTS index_embeddings_on_embedding_ivfflat
      ON embeddings USING ivfflat (embedding vector_l2_ops)
      WITH (lists = 100);
    SQL
  end
end
