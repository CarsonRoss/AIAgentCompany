FactoryBot.define do
  factory :user do
    email { "user@example.com" }
    password { "password123" }
    password_confirmation { "password123" }
    association :organization

    trait :admin do
      role { :admin }
      email { "admin@example.com" }
    end

    trait :with_custom_email do
      sequence(:email) { |n| "user#{n}@example.com" }
    end
  end
end
