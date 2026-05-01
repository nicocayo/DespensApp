class CreatePantryItems < ActiveRecord::Migration[8.0]
  def change
    create_table :pantry_items do |t|
      t.references :ingredient, null: false, foreign_key: true
      t.decimal :quantity, null: false, precision: 10, scale: 3
      t.date :expires_on

      t.timestamps
    end
  end
end
