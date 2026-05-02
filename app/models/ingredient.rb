class Ingredient < ApplicationRecord
  CATEGORIES = %w[dairy produce pantry protein grain beverage other].freeze
  SUPPORTED_LOCALES = %w[en es].freeze

  has_many :pantry_items, dependent: :destroy
  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipes, through: :recipe_ingredients
  has_many :shopping_list_items, dependent: :destroy

  store_accessor :name_translations, *SUPPORTED_LOCALES.map { |l| "name_#{l}" }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :unit, presence: true
  validates :category, inclusion: { in: CATEGORIES }, allow_blank: true

  scope :by_category, -> { order(:category, :name) }

  def localized_name(locale = I18n.locale)
    translation = name_translations&.dig("name_#{locale}")
    translation.presence || name
  end

  def localized_category(locale = I18n.locale)
    I18n.t("ingredients.categories.#{category}", locale: locale, default: category&.humanize || "—")
  end
end
