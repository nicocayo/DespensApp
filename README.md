# DespensApp

A pantry management app for people living alone. Track what you have, find out what you can cook, and generate shopping lists for what you're missing.

**Stack:** Ruby 3.2 · Rails 8 · PostgreSQL · Tailwind CSS v4 · Hotwire (Turbo + Stimulus) · Importmap

---

## Features

- **Pantry** — track ingredients with quantity and expiry date; items grouped by category with collapsible sections; low-stock and expiring-soon badges
- **Ingredients** — manage the ingredient catalog with per-ingredient units and categories
- **Recipes** — full CRUD with nested ingredient rows; collapsible ingredient/missing-from-pantry tables; "Cook it!" button that subtracts used ingredients from your pantry
- **Cook** — two tabs: recipes you can cook right now vs. ones you're almost ready for (missing 1–3 ingredients), with a one-click button to send missing items to a shopping list
- **Shopping lists** — create lists, add ingredients, check items off, bulk-add checked items to pantry
- **Hover preview** — on the recipes list, hover over a card to see a floating panel with ingredients and a step-by-step instruction navigator
- **Dark / light mode** — toggle in the nav bar, persisted in session
- **English / Spanish** — full i18n for UI and ingredient names

---

## Booting it up

### Prerequisites

| Tool | Version |
|---|---|
| Ruby | 3.2.x |
| PostgreSQL | 14+ |
| Node.js | 18+ (for Tailwind CSS watcher) |
| Bundler | `gem install bundler` |

### First time setup

```bash
# 1. Clone the repo
git clone <repo-url>
cd DespensApp

# 2. Install Ruby gems
bundle install

# 3. Create and migrate the database
bin/rails db:create db:migrate

# 4. Load sample data (20 ingredients, 5 recipes, pantry stock)
bin/rails db:seed

# 5. Start the app
bin/dev
```

`bin/dev` starts two processes via Foreman:
- Rails server on `http://localhost:3000`
- Tailwind CSS watcher (rebuilds CSS on view changes)

If `foreman` is not found after `bundle install`, run `rbenv rehash` (or `rvm rehash`) to expose the binary.

### Resetting the database

```bash
bin/rails db:drop db:create db:migrate db:seed
```

---

## Database

PostgreSQL. The schema lives in `db/schema.rb` — that file is the source of truth for the database structure.

### Tables

```
ingredients
  id, name (unique), unit, category, name_translations (jsonb), created_at, updated_at

pantry_items
  id, ingredient_id → ingredients, quantity (decimal), expires_on (date), created_at, updated_at

recipes
  id, name, description, instructions (text), prep_time_minutes, servings, created_at, updated_at

recipe_ingredients
  id, recipe_id → recipes, ingredient_id → ingredients, quantity (decimal), unit (override), created_at, updated_at

shopping_lists
  id, name, created_at, updated_at

shopping_list_items
  id, shopping_list_id → shopping_lists, ingredient_id → ingredients, quantity (decimal), checked (boolean), created_at, updated_at
```

### Relationships

```
Ingredient ──< PantryItem
           ──< RecipeIngredient >── Recipe
           ──< ShoppingListItem >── ShoppingList
```

### The JSONB column (`name_translations`)

`ingredients.name_translations` is a PostgreSQL JSONB column that stores ingredient name translations as a JSON object:

```json
{ "name_en": "Olive Oil", "name_es": "Aceite de oliva" }
```

Rails reads/writes it via `store_accessor` in the model. When the app is in Spanish, `ingredient.localized_name` returns `name_es` if present, falling back to the base `name`. To add a new language, add the locale to `Ingredient::SUPPORTED_LOCALES` and create the corresponding locale YAML file.

### Making schema changes

Always use migrations, never edit `db/schema.rb` by hand:

```bash
bin/rails generate migration AddFieldToTable field:type
bin/rails db:migrate
```

---

## Project structure

```
app/
  models/
    ingredient.rb           # CATEGORIES constant, localized_name, localized_category
    pantry_item.rb          # expiring_soon?, low_stock?, scopes
    recipe.rb               # accepts_nested_attributes_for recipe_ingredients
    recipe_ingredient.rb
    shopping_list.rb
    shopping_list_item.rb

  controllers/
    application_controller.rb         # set_locale before_action (reads session)
    pantry_items_controller.rb        # destroy → Turbo Stream remove
    recipes_controller.rb             # cook_pantry action
    cook_controller.rb                # uses PantryChecker
    shopping_lists_controller.rb      # add_to_pantry action
    shopping_list_items_controller.rb
    ingredients_controller.rb
    locales_controller.rb             # POST /locale → session[:locale]
    dark_mode_controller.rb           # POST /dark_mode → session[:dark_mode]

  services/
    pantry_checker.rb       # cookable_recipes, almost_cookable_recipes, missing_ingredients

  views/
    layouts/application.html.erb    # nav, dark mode toggle, locale switcher
    pantry_items/index.html.erb     # collapsible category groups
    recipes/show.html.erb           # collapsible sections, cook form
    recipes/index.html.erb          # hover preview card
    cook/index.html.erb             # tabbed cook page

  javascript/controllers/
    nested_form_controller.js       # dynamic ingredient rows in recipe form
    tabs_controller.js              # Cook page tab switching
    recipe_preview_controller.js    # hover preview panel + step navigator

config/
  routes.rb                 # all routes
  locales/en.yml            # all English UI strings
  locales/es.yml            # all Spanish UI strings

db/
  schema.rb                 # DB structure (auto-generated, do not edit by hand)
  seeds.rb                  # sample ingredients, recipes, pantry items
```

---

## Common tasks

### Add a new UI string
Add the key to both `config/locales/en.yml` and `config/locales/es.yml`, then use `t("your.key")` in any view.

### Add a new ingredient category
1. Add the string to `Ingredient::CATEGORIES` in `app/models/ingredient.rb`
2. Add translation keys `ingredients.categories.yourcat` in both locale files

### Add a new page
1. Create a controller + action
2. Add the route in `config/routes.rb`
3. Create the view under `app/views/your_controller/`
4. Add a nav link in `app/views/layouts/application.html.erb` if needed

### Add live DOM updates (Turbo Streams)
Wrap the element in a `turbo_frame_tag dom_id(record)` in the view, then respond in the controller:

```ruby
respond_to do |format|
  format.turbo_stream { render turbo_stream: turbo_stream.remove(record) }
  format.html { redirect_to ... }
end
```

Other stream actions: `.replace`, `.update`, `.append`, `.prepend`.

### Add a new Stimulus controller
Create `app/javascript/controllers/my_thing_controller.js` — it's auto-registered via `eagerLoadControllersFrom`. Use it in a view with `data-controller="my-thing"`.

---

## i18n

Two separate layers:

| Layer | Where | How |
|---|---|---|
| UI text | `config/locales/*.yml` | `t("key")` in views/controllers |
| Ingredient names | `ingredients.name_translations` JSONB column | `ingredient.localized_name` in views |

The active locale is stored in `session[:locale]` and applied in `ApplicationController#set_locale` on every request. The locale toggle button posts to `POST /locale`.

---

## Dark mode

The `<html>` element gets `class="dark"` when `session[:dark_mode]` is truthy, set server-side in the layout. All views use Tailwind's `dark:` variant classes. The variant is configured in `app/assets/tailwind/application.css`:

```css
@import "tailwindcss";
@variant dark (&:where(.dark, .dark *));
```

The toggle requires a full page reload (`data: { turbo: false }` on the button) because Turbo only swaps `<body>`, never `<html>`.

---

## Key service: PantryChecker

`app/services/pantry_checker.rb` — instantiate once per request, queries pantry on `initialize`:

```ruby
checker = PantryChecker.new
checker.cookable_recipes                # → [Recipe, ...]
checker.almost_cookable_recipes         # → [Recipe, ...] (missing 1–3 ingredients, sorted)
checker.missing_ingredients(recipe)     # → [{ingredient:, required:, available:, gap:, unit:}, ...]
```
