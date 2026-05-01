class PantryChecker
  def initialize
    @pantry = PantryItem.includes(:ingredient).index_by(&:ingredient_id)
  end

  def cookable_recipes
    Recipe.includes(recipe_ingredients: :ingredient).select do |recipe|
      recipe.recipe_ingredients.all? { |ri| sufficient?(ri) }
    end
  end

  def almost_cookable_recipes
    Recipe.includes(recipe_ingredients: :ingredient).reject do |recipe|
      recipe.recipe_ingredients.all? { |ri| sufficient?(ri) }
    end.map do |recipe|
      missing = missing_count(recipe)
      [recipe, missing]
    end.select { |_, count| count.between?(1, 3) }
      .sort_by { |_, count| count }
      .map(&:first)
  end

  def missing_ingredients(recipe)
    recipe.recipe_ingredients.filter_map do |ri|
      pantry_item = @pantry[ri.ingredient_id]
      available = pantry_item&.quantity || 0
      gap = ri.quantity - available

      next if gap <= 0

      {
        ingredient: ri.ingredient,
        required: ri.quantity,
        available: available,
        gap: gap,
        unit: ri.display_unit
      }
    end
  end

  private

  def sufficient?(recipe_ingredient)
    pantry_item = @pantry[recipe_ingredient.ingredient_id]
    pantry_item.present? && pantry_item.quantity >= recipe_ingredient.quantity
  end

  def missing_count(recipe)
    recipe.recipe_ingredients.count { |ri| !sufficient?(ri) }
  end
end
