require "json"

class OrdersConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      payload = message.payload.is_a?(String) ? JSON.parse(message.payload) : message.payload
      next unless payload["event_type"] == "order.created"

      items = Array(payload["items"]).map do |item|
        {
          sku: item["sku"],
          quantity: item["quantity"].to_i
        }
      end

      reserved = ReserveStockService.call(
        order_number: payload["order_number"],
        items: items
      )

      if reserved
        InventoryEventsProducer.publish_inventory_reserved(payload)
        Rails.logger.info("[inventory_service] #{payload['order_number']} reserved -> emitted inventory.reserved")
      else
        InventoryEventsProducer.publish_inventory_out_of_stock(payload)
        Rails.logger.info("[inventory_service] #{payload['order_number']} out_of_stock -> emitted inventory.out_of_stock")
      end
    end
  end
end
