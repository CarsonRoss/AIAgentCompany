FactoryBot.define do
  factory :chunk do
    document { nil }
    text { "MyText" }
    chunk_hash { "MyString" }
    tokens { 1 }
  end
end
