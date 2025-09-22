class CreateAgents < ActiveRecord::Migration[8.0]
  def up
    create_table :agents do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.jsonb :config
      t.integer :status, null: false, default: 0

      t.timestamps null: false
    end
  end

  def down
    drop_table :agents
  end
end
