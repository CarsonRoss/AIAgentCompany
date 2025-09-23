FactoryBot.define do
  factory :knowledge_source do
    organization { nil }
    agent { nil }
    type { "" }
    metadata { "" }
    status { 1 }
    ingestion_stats { "" }
  end
end
