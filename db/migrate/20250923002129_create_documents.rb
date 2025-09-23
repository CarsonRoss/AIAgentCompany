class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.references :knowledge_source, null: false, foreign_key: true
      t.string :filename, null: false
      t.string :content_type, null: false
      t.string :blob_ref, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :documents, :status
    add_index :documents, [:knowledge_source_id, :filename]
  end
end
