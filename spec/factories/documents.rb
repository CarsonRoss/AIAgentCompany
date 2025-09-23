FactoryBot.define do
  factory :document do
    knowledge_source { nil }
    filename { "MyString" }
    content_type { "MyString" }
    blob_ref { "MyString" }
    status { 1 }
  end
end
