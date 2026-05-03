Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "pantry_items#index"

  resources :ingredients
  resources :pantry_items
  resources :recipes do
    member { post :cook_pantry }
  end
  resources :shopping_lists do
    member do
      post :add_to_pantry
    end
    resources :shopping_list_items, only: [ :create, :edit, :update, :destroy ]
  end

  post "locale", to: "locales#update", as: :switch_locale
  post "dark_mode", to: "dark_mode#update", as: :switch_dark_mode

  get "cook", to: "cook#index", as: :cook
  post "cook/generate_shopping_list", to: "cook#generate_shopping_list", as: :cook_generate_shopping_list
end
