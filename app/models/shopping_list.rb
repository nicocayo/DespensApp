class ShoppingList < ApplicationRecord
  has_many :shopping_list_items, dependent: :destroy
  has_many :ingredients, through: :shopping_list_items

  validates :name, presence: true

  def checked_items
    shopping_list_items.where(checked: true)
  end

  def all_checked?
    shopping_list_items.any? && shopping_list_items.where(checked: false).none?
  end
end
