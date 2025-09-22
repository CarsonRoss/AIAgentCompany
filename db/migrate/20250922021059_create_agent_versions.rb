class CreateAgentVersions < ActiveRecord::Migration[8.0]
  def up
    create_table :agent_versions do |t|
      t.references :agent, null: false, foreign_key: true
      t.integer :version_number, null: false, default: 1
      t.jsonb :config_snapshot
      t.jsonb :validator_report

      t.timestamps null: false
    end
  end

  def down
    drop_table :agent_versions
  end
end
