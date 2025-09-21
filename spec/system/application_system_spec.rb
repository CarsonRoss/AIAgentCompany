require 'rails_helper'

RSpec.describe "Application System", type: :system do
  describe "homepage" do
    it "loads successfully" do
      visit "/up"
      expect(page).to have_current_path('/up')
    end
  end
end
