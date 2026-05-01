class PantryItemsController < ApplicationController
  before_action :set_pantry_item, only: %i[edit update destroy]

  def index
    @pantry_items = PantryItem.includes(:ingredient).by_category
    @grouped = @pantry_items.group_by { |pi| pi.ingredient.category.presence || "other" }
  end

  def new
    @pantry_item = PantryItem.new
  end

  def create
    @pantry_item = PantryItem.new(pantry_item_params)
    if @pantry_item.save
      redirect_to pantry_items_path, notice: "Item added to pantry."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @pantry_item.update(pantry_item_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to pantry_items_path, notice: "Item updated." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @pantry_item.destroy
    redirect_to pantry_items_path, notice: "Item removed from pantry."
  end

  private

  def set_pantry_item
    @pantry_item = PantryItem.find(params[:id])
  end

  def pantry_item_params
    params.require(:pantry_item).permit(:ingredient_id, :quantity, :expires_on)
  end
end
