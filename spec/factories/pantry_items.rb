FactoryBot.define do
  factory :pantry_item do
    association :ingredient
    quantity { 10.0 }
    expires_on { nil }
  end
end
