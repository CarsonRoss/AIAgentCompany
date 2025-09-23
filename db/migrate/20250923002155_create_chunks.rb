class CreateChunks < ActiveRecord::Migration[8.0]
  def change
    create_table :chunks do |t|
      t.references :document, null: false, foreign_key: true
      t.text :text, null: false
      t.string :chunk_hash, null: false
      t.integer :tokens

      t.timestamps
    end

    add_index :chunks, :chunk_hash, unique: true
    add_index :chunks, [:document_id, :id]
  end
end
