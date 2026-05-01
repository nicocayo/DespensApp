class ShoppingListItem < ApplicationRecord
  belongs_to :shopping_list
  belongs_to :ingredient

  validates :quantity, numericality: { greater_than: 0 }, allow_nil: true
end
