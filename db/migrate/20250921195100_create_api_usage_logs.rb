class CreateApiUsageLogs < ActiveRecord::Migration[8.0]
  def up
    create_table :api_usage_logs do |t|
      t.references :api_key, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.string :request_method, null: false
      t.string :request_path, null: false
      t.string :response_status, null: false
      t.integer :response_time_ms
      t.string :user_agent
      t.string :ip_address
      t.text :request_params
      t.text :response_body_preview
      t.timestamps null: false
    end

    add_index :api_usage_logs, [:api_key_id, :created_at]
    add_index :api_usage_logs, [:organization_id, :created_at]
    add_index :api_usage_logs, :created_at
  end

  def down
    drop_table :api_usage_logs
  end
end
