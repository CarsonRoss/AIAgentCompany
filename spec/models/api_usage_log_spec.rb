require 'rails_helper'

RSpec.describe ApiUsageLog, type: :model do

  describe 'scopes' do
    let(:organization) { create(:organization) }
    let(:api_key) { create(:api_key, organization: organization) }
    let!(:recent_log) { create(:api_usage_log, api_key: api_key, organization: organization, created_at: 1.hour.ago) }
    let!(:old_log) { create(:api_usage_log, api_key: api_key, organization: organization, created_at: 2.days.ago) }

    it 'finds recent logs' do
      expect(ApiUsageLog.recent).to include(recent_log)
      expect(ApiUsageLog.recent).not_to include(old_log)
    end
  end

  describe '.log_request!' do
    let(:organization) { create(:organization) }
    let(:api_key) { create(:api_key, organization: organization) }
    let(:request) { double('request', 
      request_method: 'GET',
      path: '/api/test',
      user_agent: 'Test Agent',
      remote_ip: '127.0.0.1',
      params: { 'test' => 'value' }
    ) }
    let(:response) { double('response', 
      status: 200,
      body: '{"result": "success"}'
    ) }

    it 'creates usage log with request details' do
      log = ApiUsageLog.log_request!(
        api_key: api_key,
        request: request,
        response: response,
        response_time_ms: 150
      )

      expect(log).to be_persisted
      expect(log.api_key).to eq(api_key)
      expect(log.organization).to eq(api_key.organization)
      expect(log.request_method).to eq('GET')
      expect(log.request_path).to eq('/api/test')
      expect(log.response_status).to eq('200')
      expect(log.response_time_ms).to eq(150)
      expect(log.user_agent).to eq('Test Agent')
      expect(log.ip_address).to eq('127.0.0.1')
    end

    it 'truncates response body preview' do
      long_response = double('response', 
        status: 200,
        body: 'x' * 1000
      )

      log = ApiUsageLog.log_request!(
        api_key: api_key,
        request: request,
        response: long_response
      )

      expect(log.response_body_preview.length).to eq(500)
    end
  end
end
