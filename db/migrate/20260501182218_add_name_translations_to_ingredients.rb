class AddNameTranslationsToIngredients < ActiveRecord::Migration[8.0]
  def change
    add_column :ingredients, :name_translations, :jsonb, default: {}
  end
end
