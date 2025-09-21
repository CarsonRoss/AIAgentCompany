class Rack::Attack
  # Configure cache store for rate limiting
  Rack::Attack.cache.store = Rails.cache

  # Rate limit by API key
  throttle('api_key', limit: 1000, period: 1.hour) do |req|
    if req.path.start_with?('/api/') && req.env['HTTP_AUTHORIZATION']
      scheme, token = req.env['HTTP_AUTHORIZATION'].split(' ', 2)
      if scheme == 'ApiKey' && token.present?
        # Use token digest as key for rate limiting
        Digest::SHA256.hexdigest(token)
      end
    end
  end

  # Rate limit by IP for general API access
  throttle('api_ip', limit: 100, period: 1.hour) do |req|
    req.ip if req.path.start_with?('/api/')
  end

  # Stricter rate limit for API key creation/rotation
  throttle('api_key_creation', limit: 5, period: 1.hour) do |req|
    if req.path == '/api/api_keys' && req.post?
      req.env['HTTP_AUTHORIZATION']&.split(' ', 2)&.last
    end
  end

  # Block suspicious requests
  blocklist('block_bad_ips') do |req|
    # Add IP blocking logic here if needed
    false
  end

  # Custom response for rate limited requests
  self.throttled_response = lambda do |env|
    [
      429,
      { 'Content-Type' => 'application/json' },
      [{ error: 'Rate limit exceeded. Please try again later.' }.to_json]
    ]
  end

  # Custom response for blocked requests
  self.blocklisted_response = lambda do |env|
    [
      403,
      { 'Content-Type' => 'application/json' },
      [{ error: 'Access denied.' }.to_json]
    ]
  end
end
