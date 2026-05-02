puts "Seeding database..."

# Ingredients
ingredients_data = [
  { name: "Eggs",             unit: "units", category: "protein",  name_es: "Huevos" },
  { name: "Milk",             unit: "ml",    category: "dairy",    name_es: "Leche" },
  { name: "Butter",           unit: "g",     category: "dairy",    name_es: "Mantequilla" },
  { name: "Parmesan cheese",  unit: "g",     category: "dairy",    name_es: "Queso parmesano" },
  { name: "Pasta (spaghetti)",unit: "g",     category: "pantry",   name_es: "Pasta (espagueti)" },
  { name: "Bacon (pancetta)", unit: "g",     category: "protein",  name_es: "Panceta" },
  { name: "Garlic",           unit: "units", category: "produce",  name_es: "Ajo" },
  { name: "Olive oil",        unit: "ml",    category: "pantry",   name_es: "Aceite de oliva" },
  { name: "Salt",             unit: "g",     category: "pantry",   name_es: "Sal" },
  { name: "Black pepper",     unit: "g",     category: "pantry",   name_es: "Pimienta negra" },
  { name: "Rice",             unit: "g",     category: "grain",    name_es: "Arroz" },
  { name: "Tomato (canned)",  unit: "g",     category: "pantry",   name_es: "Tomate (lata)" },
  { name: "Onion",            unit: "units", category: "produce",  name_es: "Cebolla" },
  { name: "Bell pepper",      unit: "units", category: "produce",  name_es: "Pimiento" },
  { name: "Carrot",           unit: "units", category: "produce",  name_es: "Zanahoria" },
  { name: "Broccoli",         unit: "g",     category: "produce",  name_es: "Brócoli" },
  { name: "Soy sauce",        unit: "ml",    category: "pantry",   name_es: "Salsa de soja" },
  { name: "Avocado",          unit: "units", category: "produce",  name_es: "Palta" },
  { name: "Bread (slices)",   unit: "units", category: "grain",    name_es: "Pan (rebanadas)" },
  { name: "Lemon",            unit: "units", category: "produce",  name_es: "Limón" }
]

ingredients = {}
ingredients_data.each do |attrs|
  ing = Ingredient.find_or_create_by!(name: attrs[:name]) do |i|
    i.unit = attrs[:unit]
    i.category = attrs[:category]
    i.name_es = attrs[:name_es]
  end
  ing.update!(name_es: attrs[:name_es]) if ing.name_es.blank? && attrs[:name_es].present?
  ingredients[attrs[:name]] = ing
end
puts "  Created #{ingredients.count} ingredients"

# Recipes
recipes_data = [
  {
    name: "Pasta Carbonara",
    description: "Classic Italian pasta with egg, cheese, and bacon.",
    instructions: "1. Cook spaghetti al dente.\n2. Fry pancetta until crispy.\n3. Mix eggs and parmesan in a bowl.\n4. Combine hot pasta with pancetta, remove from heat.\n5. Stir in egg mixture quickly. Season with black pepper.",
    prep_time_minutes: 20,
    servings: 2,
    ingredients: [
      { name: "Pasta (spaghetti)", quantity: 200 },
      { name: "Eggs", quantity: 3 },
      { name: "Parmesan cheese", quantity: 80 },
      { name: "Bacon (pancetta)", quantity: 100 },
      { name: "Black pepper", quantity: 5 },
      { name: "Salt", quantity: 10 }
    ]
  },
  {
    name: "Vegetable Stir Fry",
    description: "Quick and healthy vegetable stir fry with soy sauce.",
    instructions: "1. Heat oil in wok.\n2. Add garlic and onion, stir 1 min.\n3. Add carrot and bell pepper, cook 3 min.\n4. Add broccoli, stir 2 min.\n5. Pour in soy sauce, toss and serve with rice.",
    prep_time_minutes: 15,
    servings: 2,
    ingredients: [
      { name: "Broccoli", quantity: 200 },
      { name: "Bell pepper", quantity: 1 },
      { name: "Carrot", quantity: 2 },
      { name: "Onion", quantity: 1 },
      { name: "Garlic", quantity: 2 },
      { name: "Soy sauce", quantity: 30 },
      { name: "Olive oil", quantity: 15 },
      { name: "Rice", quantity: 150 }
    ]
  },
  {
    name: "Scrambled Eggs",
    description: "Creamy buttery scrambled eggs, perfect for any time.",
    instructions: "1. Crack eggs into a bowl, whisk with salt.\n2. Melt butter in a pan on medium-low.\n3. Add eggs, stir gently and constantly.\n4. Remove from heat when just set. Serve immediately.",
    prep_time_minutes: 10,
    servings: 1,
    ingredients: [
      { name: "Eggs", quantity: 3 },
      { name: "Butter", quantity: 15 },
      { name: "Salt", quantity: 2 },
      { name: "Black pepper", quantity: 1 }
    ]
  },
  {
    name: "Tomato Rice",
    description: "Simple one-pot tomato rice, great pantry meal.",
    instructions: "1. Sauté onion and garlic in olive oil.\n2. Add canned tomato, cook 5 min.\n3. Add rice and 300ml water.\n4. Simmer covered 18 min until rice is cooked. Season.",
    prep_time_minutes: 30,
    servings: 2,
    ingredients: [
      { name: "Rice", quantity: 200 },
      { name: "Tomato (canned)", quantity: 400 },
      { name: "Onion", quantity: 1 },
      { name: "Garlic", quantity: 2 },
      { name: "Olive oil", quantity: 20 },
      { name: "Salt", quantity: 5 }
    ]
  },
  {
    name: "Avocado Toast",
    description: "Quick and nutritious avocado toast with lemon.",
    instructions: "1. Toast the bread slices.\n2. Mash avocado with lemon juice, salt, and pepper.\n3. Spread on toast.\n4. Season and serve immediately.",
    prep_time_minutes: 5,
    servings: 1,
    ingredients: [
      { name: "Avocado", quantity: 1 },
      { name: "Bread (slices)", quantity: 2 },
      { name: "Lemon", quantity: 0.5 },
      { name: "Salt", quantity: 2 },
      { name: "Black pepper", quantity: 1 }
    ]
  }
]

recipes_data.each do |rdata|
  recipe = Recipe.find_or_create_by!(name: rdata[:name]) do |r|
    r.description = rdata[:description]
    r.instructions = rdata[:instructions]
    r.prep_time_minutes = rdata[:prep_time_minutes]
    r.servings = rdata[:servings]
  end

  rdata[:ingredients].each do |ri|
    ing = ingredients[ri[:name]]
    RecipeIngredient.find_or_create_by!(recipe: recipe, ingredient: ing) do |r|
      r.quantity = ri[:quantity]
    end
  end
end
puts "  Created #{recipes_data.count} recipes"

# PantryItems — partial stock so 2 are cookable, 2 are almost there
pantry_data = [
  # Scrambled eggs (cookable): needs eggs(3), butter(15), salt(2), pepper(1)
  { name: "Eggs", quantity: 6 },
  { name: "Butter", quantity: 50 },
  { name: "Salt", quantity: 100 },
  { name: "Black pepper", quantity: 20 },

  # Avocado toast (cookable): needs avocado(1), bread(2), lemon(0.5), salt(2), pepper(1)
  { name: "Avocado", quantity: 2 },
  { name: "Bread (slices)", quantity: 4 },
  { name: "Lemon", quantity: 1 },

  # Tomato rice (almost there — missing garlic and low on olive oil)
  { name: "Rice", quantity: 200 },
  { name: "Tomato (canned)", quantity: 400 },
  { name: "Onion", quantity: 2 },
  { name: "Olive oil", quantity: 10 },  # needs 20, has 10 — shortfall

  # Pasta carbonara (almost there — missing pancetta, low on parmesan)
  { name: "Pasta (spaghetti)", quantity: 200 },
  { name: "Parmesan cheese", quantity: 30, expires_on: 3.days.from_now },  # needs 80, has 30
]

pantry_data.each do |pdata|
  ing = ingredients[pdata[:name]]
  PantryItem.find_or_create_by!(ingredient: ing) do |pi|
    pi.quantity = pdata[:quantity]
    pi.expires_on = pdata[:expires_on]
  end
end
puts "  Created #{pantry_data.count} pantry items"

puts "Done! Seeded successfully."
