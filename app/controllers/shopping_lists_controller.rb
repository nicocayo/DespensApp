class ShoppingListsController < ApplicationController
  before_action :set_shopping_list, only: %i[show edit update destroy add_to_pantry]

  def index
    @shopping_lists = ShoppingList.includes(:shopping_list_items).all
  end

  def show
    @items = @shopping_list.shopping_list_items.includes(:ingredient)
    @new_item = ShoppingListItem.new
  end

  def new
    @shopping_list = ShoppingList.new
  end

  def create
    @shopping_list = ShoppingList.new(shopping_list_params)
    if @shopping_list.save
      redirect_to @shopping_list, notice: "Shopping list created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @shopping_list.update(shopping_list_params)
      redirect_to @shopping_list, notice: "Shopping list updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @shopping_list.destroy
    redirect_to shopping_lists_path, notice: "Shopping list deleted."
  end

  def add_to_pantry
    @shopping_list.checked_items.includes(:ingredient).each do |item|
      pantry_item = PantryItem.find_or_initialize_by(ingredient_id: item.ingredient_id)
      pantry_item.quantity = (pantry_item.quantity || 0) + (item.quantity || 0)
      pantry_item.save!
    end
    redirect_to @shopping_list, notice: "Checked items added to pantry."
  end

  private

  def set_shopping_list
    @shopping_list = ShoppingList.find(params[:id])
  end

  def shopping_list_params
    params.require(:shopping_list).permit(:name)
  end
end
