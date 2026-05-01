require 'rails_helper'

RSpec.describe "ShoppingListItems", type: :request do
  describe "GET /update" do
    it "returns http success" do
      get "/shopping_list_items/update"
      expect(response).to have_http_status(:success)
    end
  end

end
