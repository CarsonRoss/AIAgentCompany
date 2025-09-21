module Api
  class BaseController < ActionController::API
    include ActionController::HttpAuthentication::Token::ControllerMethods
    include ApiScopeEnforcement

    before_action :authenticate_with_api_key_or_user!
    after_action :log_api_usage, if: :api_request?

    attr_reader :current_organization, :current_user, :current_api_key

    private

    # Accept header: "Authorization: ApiKey <token>" OR Devise session fallback
    def authenticate_with_api_key_or_user!
      auth_header = request.headers["Authorization"]
      if auth_header.present?
        scheme, token = auth_header.split(" ", 2)
        if scheme == "ApiKey" && token.present?
          api_key = ApiKey.authenticate_token(token)
          return render_unauthorized unless api_key
          return render_unauthorized if api_key.revoked?

          @current_api_key = api_key
          @current_organization = api_key.organization
          api_key.update!(last_used_at: Time.current)
          return
        end
      end

      # fall back to Devise session-based auth (for UI interaction)
      if defined?(warden) && warden.authenticate?
        @current_user = warden.user
        @current_organization = current_user.organization
        return
      end

      render_unauthorized
    end

    def api_request?
      request.path.start_with?('/api/') && current_api_key.present?
    end

    def log_api_usage
      return unless current_api_key.present?
      
      start_time = request.env['rack.attack.start_time']
      response_time_ms = start_time ? ((Time.current - start_time) * 1000).round : nil
      
      ApiUsageLog.log_request!(
        api_key: current_api_key,
        request: request,
        response: response,
        response_time_ms: response_time_ms
      )
    rescue => e
      Rails.logger.error "Failed to log API usage: #{e.message}"
    end

    def render_unauthorized
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end
end
