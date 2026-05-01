require 'rails_helper'

RSpec.describe PantryItem, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:quantity) }
    it { is_expected.to validate_numericality_of(:quantity).is_greater_than_or_equal_to(0) }
  end

  describe "#expiring_soon?" do
    it "returns true when expires within 3 days" do
      item = build(:pantry_item, expires_on: 2.days.from_now)
      expect(item.expiring_soon?).to be true
    end

    it "returns false when expires after 3 days" do
      item = build(:pantry_item, expires_on: 10.days.from_now)
      expect(item.expiring_soon?).to be false
    end

    it "returns false when expires_on is nil" do
      item = build(:pantry_item, expires_on: nil)
      expect(item.expiring_soon?).to be false
    end
  end

  describe "#low_stock?" do
    it "returns true when quantity < 2" do
      item = build(:pantry_item, quantity: 1.5)
      expect(item.low_stock?).to be true
    end

    it "returns false when quantity >= 2" do
      item = build(:pantry_item, quantity: 2)
      expect(item.low_stock?).to be false
    end
  end
end
