FactoryBot.define do
  factory :api_usage_log do
    association :api_key
    association :organization
    request_method { "GET" }
    request_path { "/api/test" }
    response_status { "200" }
    response_time_ms { 150 }
    user_agent { "Test Agent" }
    ip_address { "127.0.0.1" }
    request_params { { "test" => "value" }.to_json }
    response_body_preview { '{"result": "success"}' }

    trait :error_response do
      response_status { "404" }
      response_body_preview { '{"error": "Not found"}' }
    end

    trait :slow_response do
      response_time_ms { 2000 }
    end
  end
end
