require "rails_helper"

RSpec.describe "InventoryItems API", type: :request do
  before do
    InventoryReservation.delete_all
    InventoryItem.delete_all
  end

  describe "GET /inventory_items" do
    it "returns all inventory items as JSON" do
      item1 = InventoryItem.create!(
        sku: "SKU-100",
        warehouse_code: "WH-1",
        available_quantity: 5,
        reserved_quantity: 2,
        status: "active"
      )
      item2 = InventoryItem.create!(
        sku: "SKU-200",
        warehouse_code: "WH-2",
        available_quantity: 0,
        reserved_quantity: 3,
        status: "out_of_stock"
      )

      get "/inventory_items"

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.map { |item| item["id"] }).to contain_exactly(item1.id, item2.id)
      expect(body.map { |item| item["sku"] }).to contain_exactly("SKU-100", "SKU-200")
    end
  end

  describe "GET /inventory_items/:id" do
    it "returns a single inventory item with status 200" do
      item = InventoryItem.create!(
        sku: "SKU-100",
        warehouse_code: "WH-1",
        available_quantity: 5,
        reserved_quantity: 2,
        status: "active"
      )

      get "/inventory_items/#{item.id}"

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["id"]).to eq(item.id)
      expect(body["sku"]).to eq("SKU-100")
      expect(body["available_quantity"]).to eq(5)
      expect(body["reserved_quantity"]).to eq(2)
    end

    it "returns 404 when the inventory item does not exist" do
      get "/inventory_items/999999"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /up" do
    it "returns 200 for the health check" do
      get "/up"

      expect(response).to have_http_status(:ok)
    end
  end
end
