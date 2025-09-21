class AddOrganizationToUsers < ActiveRecord::Migration[8.0]
  def up
    add_reference :users, :organization, null: true, foreign_key: true

    # Keep nullable during initial rollout; app logic will enforce presence on signup.
  end

  def down
    remove_reference :users, :organization, foreign_key: true
  end
end
