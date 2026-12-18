class ReserveStockService
  class ReservationError < StandardError; end

  def self.call(order_number:, items:)
    new(order_number: order_number, items: items).call
  end

  def initialize(order_number:, items:)
    @order_number = order_number
    @items = Array(items)
  end

  def call
    return false if @order_number.blank? || @items.empty?

    ActiveRecord::Base.transaction do
      normalized_items.each { |entry| reserve_item(entry[:sku], entry[:quantity]) }
    end

    true
  rescue ReservationError
    false
  end

  private

  def reserve_item(sku, quantity)
    raise ReservationError if sku.blank? || quantity <= 0

    inventory_item = InventoryItem.find_by(sku: sku)
    raise ReservationError if inventory_item.nil?

    inventory_item.with_lock do
      apply_reservation(inventory_item, sku, quantity)
    end
  end

  def apply_reservation(inventory_item, sku, quantity)
    return if InventoryReservation.exists?(order_number: @order_number, sku: sku)
    raise ReservationError if inventory_item.available_quantity < quantity

    deduct_stock!(inventory_item, quantity)
    create_reservation!(sku, quantity)
  end

  def deduct_stock!(inventory_item, quantity)
    new_available = inventory_item.available_quantity - quantity
    new_status = new_available.zero? ? "out_of_stock" : inventory_item.status

    inventory_item.update!(
      available_quantity: new_available,
      reserved_quantity: inventory_item.reserved_quantity + quantity,
      status: new_status
    )
  end

  def create_reservation!(sku, quantity)
    InventoryReservation.create!(
      order_number: @order_number,
      sku: sku,
      quantity: quantity,
      status: "reserved"
    )
  end

  def normalized_items
    @items
      .map { |item| { sku: (item[:sku] || item["sku"]).to_s, quantity: (item[:quantity] || item["quantity"]).to_i } }
      .sort_by { |item| item[:sku] }
  end
end
