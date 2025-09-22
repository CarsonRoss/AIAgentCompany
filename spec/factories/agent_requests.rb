FactoryBot.define do
  factory :agent_request do
    organization { nil }
    user { nil }
    title { "MyString" }
    agent_goal { "MyText" }
    description { "MyText" }
    integration_type { "MyString" }
    sample_data { "" }
    config { "" }
    status { 1 }
  end
end
