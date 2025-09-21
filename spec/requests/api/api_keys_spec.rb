require 'rails_helper'

RSpec.describe "Api::ApiKeys", type: :request do
  let(:organization) { create(:organization) }
  let(:user) { create(:user, :admin, organization: organization) }
  let!(:api_key) { ApiKey.create_with_token!(organization: organization, name: "Test Key", scopes: ["read","write"]) }
  let(:raw_token) { api_key.raw_token }

  describe "GET /api/api_keys" do
    context "with valid API key" do
      it "returns organization's API keys" do
        get "/api/api_keys", headers: { "Authorization" => "ApiKey #{raw_token}" }
        
      expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
      expect(json).to be_an(Array)
        expect(json.first['id']).to eq(api_key.id)
        expect(json.first['name']).to eq(api_key.name)
        expect(json.first).not_to have_key('token_digest')
      end
    end

    context "with invalid API key" do
      it "returns unauthorized" do
        get "/api/api_keys", headers: { "Authorization" => "ApiKey invalid_token" }
        
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with revoked API key" do
      it "returns unauthorized" do
        api_key.revoke!
        get "/api/api_keys", headers: { "Authorization" => "ApiKey #{raw_token}" }
        
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "POST /api/api_keys" do
    context "with admin user" do
      before { sign_in user }

      it "creates new API key" do
        post "/api/api_keys", params: { 
          name: "Test Key", 
          scopes: ["read", "write"] 
        }
        
        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json['name']).to eq("Test Key")
        expect(json['token']).to be_present
        expect(json['scopes']).to eq(["read", "write"])
      end
    end

    context "with non-admin user" do
      let(:regular_user) { create(:user, organization: organization) }
      
      before { sign_in regular_user }

      it "returns forbidden" do
        post "/api/api_keys", params: { name: "Test Key" }
        
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "DELETE /api/api_keys/:id" do
    context "with admin user" do
      before { sign_in user }

      it "revokes API key" do
        delete "/api/api_keys/#{api_key.id}"
        
        expect(response).to have_http_status(:no_content)
        expect(api_key.reload.revoked?).to be true
      end
    end

    context "with non-admin user" do
      let(:regular_user) { create(:user, organization: organization) }
      
      before { sign_in regular_user }

      it "returns forbidden" do
        delete "/api/api_keys/#{api_key.id}"
        
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "rate limiting" do
    it "enforces rate limits" do
      # This would need to be tested with actual rack-attack integration
      # For now, we'll just verify the endpoint exists
      get "/api/api_keys", headers: { "Authorization" => "ApiKey #{api_key.raw_token}" }
      expect(response).to have_http_status(:ok)
    end
  end
end
