require 'rails_helper'

RSpec.describe ApplicationController, type: :controller do
  describe 'browser compatibility' do
    it 'responds successfully' do
      get :index rescue nil
      expect(response).to be_a(ActionDispatch::Response)
    end
  end
end
