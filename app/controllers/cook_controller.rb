class CookController < ApplicationController
  def index
    checker = PantryChecker.new
    @cookable = checker.cookable_recipes
    @almost = checker.almost_cookable_recipes.map do |recipe|
      { recipe: recipe, missing: checker.missing_ingredients(recipe) }
    end
  end

  def generate_shopping_list
    recipe = Recipe.find(params[:recipe_id])
    checker = PantryChecker.new
    missing = checker.missing_ingredients(recipe)

    list = ShoppingList.create!(name: "Missing for #{recipe.name}")
    missing.each do |m|
      list.shopping_list_items.create!(
        ingredient: m[:ingredient],
        quantity: m[:gap]
      )
    end

    redirect_to list, notice: "Shopping list created for #{recipe.name}."
  end
end
