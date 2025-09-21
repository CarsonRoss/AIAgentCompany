class CreateApiKeys < ActiveRecord::Migration[8.0]
  def up
    create_table :api_keys do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :name
      t.string :token_digest, null: false
      t.string :scopes
      t.datetime :revoked_at
      t.datetime :last_used_at
      t.timestamps null: false
    end

    add_index :api_keys, :token_digest, unique: true
  end

  def down
    drop_table :api_keys
  end
end
