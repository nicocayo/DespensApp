class Ingredient < ApplicationRecord
  CATEGORIES = %w[dairy produce pantry protein grain beverage other].freeze

  has_many :pantry_items, dependent: :destroy
  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipes, through: :recipe_ingredients
  has_many :shopping_list_items, dependent: :destroy

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :unit, presence: true
  validates :category, inclusion: { in: CATEGORIES }, allow_blank: true

  scope :by_category, -> { order(:category, :name) }
end
