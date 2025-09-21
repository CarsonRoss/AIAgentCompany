module Api
  class ApiKeysController < Api::BaseController
    before_action :require_org_user!
    before_action :check_admin_permissions, only: [:create, :destroy]

    # GET /api/api_keys
    def index
      render json: current_organization.api_keys.select(:id, :name, :scopes, :revoked_at, :created_at, :last_used_at)
    end

    # POST /api/api_keys
    def create
      api_key = ApiKey.create_with_token!(
        organization: current_organization,
        name: params[:name] || "API Key",
        scopes: Array(params[:scopes] || ["read", "write"])
      )

      # IMPORTANT: raw_token only shown once; client must persist it
      render json: { 
        id: api_key.id, 
        token: api_key.raw_token, 
        name: api_key.name,
        scopes: api_key.scopes.split(","),
        created_at: api_key.created_at
      }, status: :created
    end

    # DELETE /api/api_keys/:id  -> revoke
    def destroy
      api_key = current_organization.api_keys.find(params[:id])
      api_key.revoke!
      head :no_content
    end

    private

    def require_org_user!
      render json: { error: "not authenticated" }, status: :unauthorized unless current_organization.present?
    end

    def check_admin_permissions
      unless current_user&.admin? || current_user&.super_admin?
        render json: { error: "forbidden" }, status: :forbidden
      end
    end
  end
end
