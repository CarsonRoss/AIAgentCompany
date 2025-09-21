require 'rails_helper'

RSpec.describe ApiKey, type: :model do
  describe 'scopes' do
    let(:organization) { create(:organization) }
    let!(:active_key) { create(:api_key, organization: organization, revoked_at: nil) }
    let!(:revoked_key) { create(:api_key, organization: organization, revoked_at: 1.day.ago) }

    it 'finds active keys' do
      expect(ApiKey.active).to include(active_key)
      expect(ApiKey.active).not_to include(revoked_key)
    end

    it 'finds keys with specific scope' do
      read_key = create(:api_key, scopes: 'read')
      write_key = create(:api_key, scopes: 'write')
      
      expect(ApiKey.with_scope('read')).to include(read_key)
      expect(ApiKey.with_scope('read')).not_to include(write_key)
    end
  end

  describe '.create_with_token!' do
    let(:organization) { create(:organization) }
    it 'creates API key with secure token' do
      api_key = ApiKey.create_with_token!(organization: organization, name: 'Test Key', scopes: ['read','write'])

      expect(api_key).to be_persisted
      expect(api_key.raw_token).to be_present
      expect(api_key.raw_token.length).to eq(43) # urlsafe_base64(32)
      expect(api_key.token_digest).to eq(Digest::SHA256.hexdigest(api_key.raw_token))
      expect(api_key.scopes).to eq('read,write')
    end

    it 'does not store raw token in database' do
      api_key = ApiKey.create_with_token!(organization: organization)
      reloaded_key = ApiKey.find(api_key.id)
      
      expect(reloaded_key.raw_token).to be_nil
      expect(reloaded_key.token_digest).to be_present
    end
  end

  describe '.authenticate_token' do
    let(:organization) { create(:organization) }
    let(:api_key) { create(:api_key, organization: organization) }

    it 'authenticates valid token' do
      # We need to recreate the token since we can't access raw_token after creation
      token = SecureRandom.urlsafe_base64(32)
      digest = Digest::SHA256.hexdigest(token)
      api_key.update!(token_digest: digest)
      
      expect(ApiKey.authenticate_token(token)).to eq(api_key)
    end

    it 'rejects invalid token' do
      expect(ApiKey.authenticate_token('invalid')).to be_nil
    end

    it 'rejects revoked key' do
      api_key.revoke!
      expect(ApiKey.authenticate_token('any_token')).to be_nil
    end
  end

  describe '#revoke!' do
    let(:organization) { create(:organization) }
    let(:api_key) { create(:api_key, organization: organization) }

    it 'sets revoked_at timestamp' do
      freeze_time do
        api_key.revoke!
        expect(api_key.revoked_at).to eq(Time.current)
      end
    end
  end

  describe '#scopes_array' do
    it 'returns array of scopes' do
      organization = create(:organization)
      api_key = create(:api_key, organization: organization, scopes: 'read,write,admin')
      expect(api_key.scopes_array).to eq(['read', 'write', 'admin'])
    end
  end

  describe '#has_scope?' do
    let(:organization) { create(:organization) }
    let(:api_key) { create(:api_key, organization: organization, scopes: 'read,write') }

    it 'returns true for existing scope' do
      expect(api_key.has_scope?('read')).to be true
      expect(api_key.has_scope?('write')).to be true
    end

    it 'returns false for missing scope' do
      expect(api_key.has_scope?('admin')).to be false
    end
  end

  describe '#usage_stats' do
    let(:organization) { create(:organization) }
    let(:api_key) { create(:api_key, organization: organization) }

    it 'returns usage statistics' do
      create(:api_usage_log, api_key: api_key, response_status: '200', response_time_ms: 100)
      create(:api_usage_log, api_key: api_key, response_status: '404', response_time_ms: 200)
      
      stats = api_key.usage_stats
      expect(stats[:total_requests]).to eq(2)
      expect(stats[:avg_response_time]).to eq(150.0)
      expect(stats[:error_rate]).to eq(50.0)
    end
  end
end