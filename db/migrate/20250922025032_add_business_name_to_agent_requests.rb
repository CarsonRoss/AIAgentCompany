class AddBusinessNameToAgentRequests < ActiveRecord::Migration[8.0]
  def up
    add_column :agent_requests, :business_name, :string
  end

  def down
    remove_column :agent_requests, :business_name
  end
end
