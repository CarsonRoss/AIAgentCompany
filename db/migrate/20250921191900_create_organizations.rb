class CreateOrganizations < ActiveRecord::Migration[8.0]
  def up
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :plan
      t.text :settings
      t.string :api_key, null: false
      t.timestamps null: false
    end

    add_index :organizations, :api_key, unique: true
  end

  def down
    drop_table :organizations
  end
end
