class PantryItem < ApplicationRecord
  belongs_to :ingredient

  validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :expiring_soon, -> { where(expires_on: ..3.days.from_now).where.not(expires_on: nil) }
  scope :low_stock, -> { where("quantity < ?", 2) }
  scope :by_category, -> { joins(:ingredient).order("ingredients.category", "ingredients.name") }

  def expiring_soon?
    expires_on.present? && expires_on <= 3.days.from_now
  end

  def low_stock?
    quantity < 2
  end
end
