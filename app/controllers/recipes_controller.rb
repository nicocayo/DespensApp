class RecipesController < ApplicationController
  before_action :set_recipe, only: %i[show edit update destroy]

  def index
    @recipes = Recipe.includes(recipe_ingredients: :ingredient).all
  end

  def show
    checker = PantryChecker.new
    @missing = checker.missing_ingredients(@recipe)
    @shopping_lists = ShoppingList.all
  end

  def new
    @recipe = Recipe.new
    @recipe.recipe_ingredients.build
  end

  def create
    @recipe = Recipe.new(recipe_params)
    if @recipe.save
      redirect_to @recipe, notice: t("recipes.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @recipe.update(recipe_params)
      redirect_to @recipe, notice: t("recipes.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recipe.destroy
    redirect_to recipes_path, notice: t("recipes.deleted")
  end

  private

  def set_recipe
    @recipe = Recipe.includes(recipe_ingredients: :ingredient).find(params[:id])
  end

  def recipe_params
    params.require(:recipe).permit(
      :name, :description, :instructions, :prep_time_minutes, :servings,
      recipe_ingredients_attributes: %i[id ingredient_id quantity unit _destroy]
    )
  end
end
