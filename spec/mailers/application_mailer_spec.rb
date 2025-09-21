require 'rails_helper'

RSpec.describe ApplicationMailer, type: :mailer do
  describe 'default configuration' do
    it 'has default from address' do
      expect(ApplicationMailer.default[:from]).to be_present
    end
  end
end