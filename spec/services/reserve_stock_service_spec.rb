require "rails_helper"

RSpec.describe ReserveStockService do
  before do
    InventoryReservation.delete_all
    InventoryItem.delete_all
  end

  let!(:item_a) do
    InventoryItem.create!(
      sku: "SKU-A",
      warehouse_code: "WH-1",
      available_quantity: 10,
      reserved_quantity: 0,
      status: "active"
    )
  end

  let!(:item_b) do
    InventoryItem.create!(
      sku: "SKU-B",
      warehouse_code: "WH-1",
      available_quantity: 3,
      reserved_quantity: 1,
      status: "active"
    )
  end

  it "reserves stock for multiple items and marks out_of_stock when available_quantity reaches 0" do
    result = described_class.call(
      order_number: "ORD-100",
      items: [
        { sku: "SKU-A", quantity: 4 },
        { sku: "SKU-B", quantity: 3 }
      ]
    )

    expect(result).to be(true)

    item_a.reload
    expect(item_a.available_quantity).to eq(6)
    expect(item_a.reserved_quantity).to eq(4)
    expect(item_a.status).to eq("active")

    item_b.reload
    expect(item_b.available_quantity).to eq(0)
    expect(item_b.reserved_quantity).to eq(4)
    expect(item_b.status).to eq("out_of_stock")

    res_a = InventoryReservation.find_by!(order_number: "ORD-100", sku: "SKU-A")
    expect(res_a.quantity).to eq(4)
    expect(res_a.status).to eq("reserved")

    res_b = InventoryReservation.find_by!(order_number: "ORD-100", sku: "SKU-B")
    expect(res_b.quantity).to eq(3)
    expect(res_b.status).to eq("reserved")
  end

  it "prevents double-reservation for the same [order_number, sku]" do
    expect(described_class.call(order_number: "ORD-101", items: [ { sku: "SKU-A", quantity: 2 } ])).to be(true)
    expect(described_class.call(order_number: "ORD-101", items: [ { sku: "SKU-A", quantity: 2 } ])).to be(true)

    item_a.reload
    expect(item_a.available_quantity).to eq(8)
    expect(item_a.reserved_quantity).to eq(2)
    expect(InventoryReservation.where(order_number: "ORD-101", sku: "SKU-A").count).to eq(1)
  end

  it "rolls back and returns false when any item is missing" do
    result = described_class.call(
      order_number: "ORD-102",
      items: [
        { sku: "SKU-A", quantity: 2 },
        { sku: "SKU-MISSING", quantity: 1 }
      ]
    )

    expect(result).to be(false)

    item_a.reload
    expect(item_a.available_quantity).to eq(10)
    expect(item_a.reserved_quantity).to eq(0)
    expect(InventoryReservation.where(order_number: "ORD-102").count).to eq(0)
  end

  it "rolls back and returns false when any item has insufficient stock" do
    result = described_class.call(
      order_number: "ORD-103",
      items: [
        { sku: "SKU-A", quantity: 2 },
        { sku: "SKU-B", quantity: 5 }
      ]
    )

    expect(result).to be(false)

    item_a.reload
    expect(item_a.available_quantity).to eq(10)
    expect(item_a.reserved_quantity).to eq(0)

    item_b.reload
    expect(item_b.available_quantity).to eq(3)
    expect(item_b.reserved_quantity).to eq(1)
    expect(item_b.status).to eq("active")

    expect(InventoryReservation.where(order_number: "ORD-103").count).to eq(0)
  end
end
