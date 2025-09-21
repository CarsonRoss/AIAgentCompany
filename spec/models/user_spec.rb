require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it 'validates format of email' do
      user = build(:user, email: 'invalid-email')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include('is invalid')
    end

    it 'validates uniqueness of email' do
      create(:user, email: 'test@example.com')
      user = build(:user, email: 'test@example.com')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include('has already been taken')
    end

    it 'validates password length' do
      user = build(:user, password: '12345')
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include('is too short (minimum is 6 characters)')
    end
  end

  describe 'factory' do
    it 'creates a valid user' do
      user = build(:user)
      expect(user).to be_valid
    end

    it 'creates user with admin email' do
      user = build(:user, :admin)
      expect(user.email).to eq('admin@example.com')
    end

    it 'creates user with custom email' do
      user = build(:user, :with_custom_email)
      expect(user.email).to match(/user\d+@example\.com/)
    end
  end

  describe 'organization association' do
    it 'destroys user when organization is destroyed' do
      organization = create(:organization)
      user = create(:user, organization: organization)
      user_id = user.id

      organization.destroy
      expect(User.find_by(id: user_id)).to be_nil
    end
  end

  describe 'devise authentication' do
    it 'can authenticate with valid credentials' do
      user = create(:user, email: 'test@example.com', password: 'password123')
      expect(user.valid_password?('password123')).to be true
    end

    it 'cannot authenticate with invalid credentials' do
      user = create(:user, email: 'test@example.com', password: 'password123')
      expect(user.valid_password?('wrongpassword')).to be false
    end
  end
end
