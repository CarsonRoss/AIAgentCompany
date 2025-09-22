FactoryBot.define do
  factory :agent do
    organization { nil }
    user { nil }
    name { "MyString" }
    description { "MyText" }
    config { "" }
    status { 1 }
  end
end
