FactoryBot.define do
  factory :shopping_list_item do
    shopping_list { nil }
    ingredient { nil }
    quantity { "9.99" }
    checked { false }
  end
end
