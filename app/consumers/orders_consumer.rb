require "json"

class OrdersConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      payload = message.payload.is_a?(String) ? JSON.parse(message.payload) : message.payload
      next unless payload["event_type"] == "order.created"

      items = Array(payload["items"]).map do |item|
        {
          sku: item["sku"] || item[:sku],
          quantity: (item["quantity"] || item[:quantity]).to_i
        }
      end

      reserved = ReserveStockService.call(
        order_number: payload["order_number"],
        items: items
      )

      event_type = reserved ? "inventory.reserved" : "inventory.out_of_stock"
      InventoryEventsProducer.publish(event_type: event_type, order_payload: payload)

      Rails.logger.info(
        "[inventory_service OrdersConsumer] order=#{payload['order_number']} result=#{event_type}"
      )
    end
  end
end
