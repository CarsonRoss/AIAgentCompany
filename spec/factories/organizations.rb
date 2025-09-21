FactoryBot.define do
  factory :organization do
    name { "Test Organization" }
    plan { "basic" }
    settings { { "theme" => "light" } }

    trait :premium do
      plan { "premium" }
    end

    trait :with_custom_name do
      sequence(:name) { |n| "Organization #{n}" }
    end
  end
end
