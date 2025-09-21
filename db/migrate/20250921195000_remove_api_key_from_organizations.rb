class RemoveApiKeyFromOrganizations < ActiveRecord::Migration[8.0]
  def up
    remove_index :organizations, :api_key
    remove_column :organizations, :api_key
  end

  def down
    add_column :organizations, :api_key, :string, null: false
    add_index :organizations, :api_key, unique: true
  end
end
