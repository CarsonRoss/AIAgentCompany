require 'rails_helper'

RSpec.describe "Application Integration", type: :integration do
  describe "basic functionality" do
    it "can create and manage organizations" do
      organization = create(:organization, name: "Test Org")
      expect(organization).to be_persisted
      expect(organization.name).to eq("Test Org")
    end

    it "can create and manage users" do
      organization = create(:organization)
      user = create(:user, organization: organization)
      expect(user).to be_persisted
      expect(user.organization).to eq(organization)
    end
  end
end