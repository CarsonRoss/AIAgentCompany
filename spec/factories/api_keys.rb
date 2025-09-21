FactoryBot.define do
  factory :api_key do
    association :organization
    name { "Test API Key" }
    token_digest { Digest::SHA256.hexdigest(SecureRandom.urlsafe_base64(32)) }
    scopes { "read,write" }
    last_used_at { nil }

    trait :revoked do
      revoked_at { 1.day.ago }
    end

    trait :read_only do
      scopes { "read" }
    end

    trait :write_only do
      scopes { "write" }
    end

    trait :admin do
      scopes { "read,write,admin" }
    end
  end
end