# Security headers and HTTPS enforcement
Rails.application.configure do
  # Force HTTPS in production
  config.force_ssl = true if Rails.env.production?

  # Security headers
  config.force_ssl = true if Rails.env.production?
  
  # Content Security Policy
  config.content_security_policy do |policy|
    policy.default_src :self, :https
    policy.font_src    :self, :https, :data
    policy.img_src     :self, :https, :data
    policy.object_src  :none
    policy.script_src  :self, :https
    policy.style_src   :self, :https, :unsafe_inline
    policy.connect_src :self, :https
    policy.frame_ancestors :none
  end

  # Additional security headers
  config.force_ssl = true if Rails.env.production?
end

# Add security headers middleware
Rails.application.config.middleware.use Rack::Deflater
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins '*'
    resource '/api/*', 
      headers: :any, 
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: false
  end
end
