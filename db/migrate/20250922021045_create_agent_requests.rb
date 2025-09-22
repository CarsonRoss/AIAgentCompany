class CreateAgentRequests < ActiveRecord::Migration[8.0]
  def up
    create_table :agent_requests do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.text :agent_goal
      t.text :description
      t.string :integration_type
      t.jsonb :sample_data
      t.jsonb :config
      t.integer :status, null: false, default: 0

      t.timestamps null: false
    end
  end

  def down
    drop_table :agent_requests
  end
end
