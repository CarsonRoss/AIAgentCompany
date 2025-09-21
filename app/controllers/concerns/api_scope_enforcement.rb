module ApiScopeEnforcement
  extend ActiveSupport::Concern

  included do
    before_action :check_api_key_scopes, if: :api_request?
  end

  private

  def api_request?
    request.path.start_with?('/api/') && current_api_key.present?
  end

  def check_api_key_scopes
    return unless current_api_key.present?

    required_scopes = required_scopes_for_action
    return if required_scopes.empty?

    api_key_scopes = current_api_key.scopes.split(',').map(&:strip)
    missing_scopes = required_scopes - api_key_scopes

    if missing_scopes.any?
      render json: { 
        error: "Insufficient permissions", 
        required_scopes: required_scopes,
        missing_scopes: missing_scopes
      }, status: :forbidden
    end
  end

  def required_scopes_for_action
    case action_name
    when 'index', 'show'
      ['read']
    when 'create', 'update', 'destroy'
      ['write']
    else
      []
    end
  end
end
