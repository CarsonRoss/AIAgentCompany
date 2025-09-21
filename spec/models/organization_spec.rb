require 'rails_helper'

RSpec.describe Organization, type: :model do
  describe 'associations' do
    it { should have_many(:users).dependent(:destroy) }
    it { should have_many(:api_keys).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
  end

  describe 'api key management' do
    it 'can create a primary api key when missing' do
      organization = create(:organization)
      created = organization.ensure_primary_api_key!
      expect(created).to be_present
      expect(created).to be_persisted
      expect(created.scopes).to eq('read,write')
    end

    it 'does not create a second primary key if one exists' do
      organization = create(:organization)
      first = organization.ensure_primary_api_key!
      second = organization.ensure_primary_api_key!
      expect(second.id).to eq(first.id)
    end
  end

  describe 'factory' do
    it 'creates a valid organization' do
      organization = build(:organization)
      expect(organization).to be_valid
    end

    it 'creates organization with premium plan' do
      organization = build(:organization, :premium)
      expect(organization.plan).to eq('premium')
    end

    it 'creates organization with custom name' do
      organization = build(:organization, :with_custom_name)
      expect(organization.name).to match(/Organization \d+/)
    end
  end

  # No database unique constraint on organizations api_key after consolidation
end
