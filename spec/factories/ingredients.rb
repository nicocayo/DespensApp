FactoryBot.define do
  factory :ingredient do
    sequence(:name) { |n| "Ingredient #{n}" }
    unit { "g" }
    category { "pantry" }
  end
end
