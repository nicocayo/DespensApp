require 'rails_helper'

RSpec.describe PantryChecker, type: :model do
  let(:flour)  { create(:ingredient, name: "Flour", unit: "g") }
  let(:eggs)   { create(:ingredient, name: "Eggs", unit: "units") }
  let(:butter) { create(:ingredient, name: "Butter", unit: "g") }

  def build_recipe(name, ingredient_quantities)
    recipe = create(:recipe, name: name)
    ingredient_quantities.each do |ing, qty|
      create(:recipe_ingredient, recipe: recipe, ingredient: ing, quantity: qty)
    end
    recipe
  end

  describe "#cookable_recipes" do
    context "when all ingredients are present with sufficient quantity" do
      it "includes the recipe" do
        recipe = build_recipe("Pancakes", flour => 200, eggs => 2)
        create(:pantry_item, ingredient: flour, quantity: 300)
        create(:pantry_item, ingredient: eggs, quantity: 4)

        expect(described_class.new.cookable_recipes).to include(recipe)
      end
    end

    context "when an ingredient is missing from the pantry" do
      it "does not include the recipe" do
        recipe = build_recipe("Pancakes", flour => 200, eggs => 2)
        create(:pantry_item, ingredient: flour, quantity: 300)
        # eggs not in pantry

        expect(described_class.new.cookable_recipes).not_to include(recipe)
      end
    end

    context "when an ingredient quantity is insufficient" do
      it "does not include the recipe" do
        recipe = build_recipe("Pancakes", flour => 200, eggs => 2)
        create(:pantry_item, ingredient: flour, quantity: 100)  # needs 200, has 100
        create(:pantry_item, ingredient: eggs, quantity: 4)

        expect(described_class.new.cookable_recipes).not_to include(recipe)
      end
    end
  end

  describe "#almost_cookable_recipes" do
    it "returns recipes missing 1-3 ingredients" do
      pancakes  = build_recipe("Pancakes", flour => 200, eggs => 2)
      omelette  = build_recipe("Omelette", eggs => 3, butter => 20)

      create(:pantry_item, ingredient: flour, quantity: 100)  # short by 100
      # eggs and butter not in pantry

      almost = described_class.new.almost_cookable_recipes
      expect(almost).to include(pancakes)
      expect(almost).to include(omelette)
    end

    it "sorts ascending by number of missing items" do
      one_miss  = build_recipe("EggyDish", eggs => 2)
      two_miss  = build_recipe("FBDish", flour => 200, butter => 30)

      # flour in pantry but short, eggs and butter missing
      create(:pantry_item, ingredient: flour, quantity: 100)

      almost = described_class.new.almost_cookable_recipes
      one_idx = almost.index(one_miss)
      two_idx = almost.index(two_miss)

      expect(one_idx).to be < two_idx
    end

    it "does not include fully cookable recipes" do
      cookable = build_recipe("Easy Eggs", eggs => 2)
      create(:pantry_item, ingredient: eggs, quantity: 5)

      checker = described_class.new
      expect(checker.cookable_recipes).to include(cookable)
      expect(checker.almost_cookable_recipes).not_to include(cookable)
    end

    it "excludes recipes with more than 3 missing items" do
      ing4 = create(:ingredient, name: "Sugar", unit: "g")
      ing5 = create(:ingredient, name: "Vanilla", unit: "ml")
      many_missing = build_recipe("Cake", flour => 200, eggs => 2, butter => 100, ing4 => 50, ing5 => 10)
      # none in pantry => 5 missing

      expect(described_class.new.almost_cookable_recipes).not_to include(many_missing)
    end
  end

  describe "#missing_ingredients" do
    it "returns ingredients with a positive gap" do
      recipe = build_recipe("Pancakes", flour => 200, eggs => 2)
      create(:pantry_item, ingredient: flour, quantity: 100)
      # eggs not in pantry

      result = described_class.new.missing_ingredients(recipe)
      expect(result.map { |r| r[:ingredient] }).to include(eggs, flour)
    end

    it "returns the correct gap for a shortfall ingredient" do
      recipe = build_recipe("Pancakes", flour => 200, eggs => 2)
      create(:pantry_item, ingredient: flour, quantity: 100)
      create(:pantry_item, ingredient: eggs, quantity: 4)

      result = described_class.new.missing_ingredients(recipe)
      flour_entry = result.find { |r| r[:ingredient] == flour }

      expect(flour_entry[:gap]).to eq(100)
      expect(flour_entry[:required]).to eq(200)
      expect(flour_entry[:available]).to eq(100)
    end

    it "returns zero available for a missing ingredient" do
      recipe = build_recipe("Pancakes", flour => 200, eggs => 2)
      create(:pantry_item, ingredient: flour, quantity: 300)

      result = described_class.new.missing_ingredients(recipe)
      eggs_entry = result.find { |r| r[:ingredient] == eggs }

      expect(eggs_entry[:available]).to eq(0)
      expect(eggs_entry[:gap]).to eq(2)
    end

    it "does not include ingredients that are sufficiently stocked" do
      recipe = build_recipe("Buttered Eggs", butter => 50, eggs => 2)
      create(:pantry_item, ingredient: butter, quantity: 100)
      create(:pantry_item, ingredient: eggs, quantity: 4)

      expect(described_class.new.missing_ingredients(recipe)).to be_empty
    end
  end
end
