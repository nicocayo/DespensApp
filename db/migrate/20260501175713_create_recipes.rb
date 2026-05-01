class CreateRecipes < ActiveRecord::Migration[8.0]
  def change
    create_table :recipes do |t|
      t.string :name, null: false
      t.text :description
      t.text :instructions
      t.integer :prep_time_minutes
      t.integer :servings

      t.timestamps
    end
  end
end
