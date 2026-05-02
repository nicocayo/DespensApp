class ShoppingListItemsController < ApplicationController
  before_action :set_shopping_list
  before_action :set_item, only: %i[edit update destroy]

  def edit
  end

  def create
    @item = @shopping_list.shopping_list_items.build(item_params)
    if @item.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @shopping_list }
      end
    else
      redirect_to @shopping_list, alert: "Could not add item."
    end
  end

  def update
    @item.update(item_params)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @shopping_list }
    end
  end

  def destroy
    @item.destroy
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @shopping_list }
    end
  end

  private

  def set_shopping_list
    @shopping_list = ShoppingList.find(params[:shopping_list_id])
  end

  def set_item
    @item = @shopping_list.shopping_list_items.find(params[:id])
  end

  def item_params
    params.require(:shopping_list_item).permit(:ingredient_id, :quantity, :checked)
  end
end
