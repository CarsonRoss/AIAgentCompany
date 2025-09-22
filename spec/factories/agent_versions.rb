FactoryBot.define do
  factory :agent_version do
    agent { nil }
    version_number { 1 }
    config_snapshot { "" }
    validator_report { "" }
  end
end
