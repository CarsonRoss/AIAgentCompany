class CreateKnowledgeSources < ActiveRecord::Migration[8.0]
  def change
    create_table :knowledge_sources do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :agent, null: false, foreign_key: true
      t.string :source_type, null: false
      t.jsonb :metadata, default: {}
      t.integer :status, null: false, default: 0
      t.jsonb :ingestion_stats

      t.timestamps
    end

    add_index :knowledge_sources, :source_type
    add_index :knowledge_sources, :metadata, using: :gin
    add_index :knowledge_sources, [:organization_id, :agent_id]
  end
end
