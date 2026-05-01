FactoryBot.define do
  factory :recipe do
    sequence(:name) { |n| "Recipe #{n}" }
    description { "A tasty dish" }
    instructions { "Cook and serve." }
    prep_time_minutes { 20 }
    servings { 2 }
  end
end
