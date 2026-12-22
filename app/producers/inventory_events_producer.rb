require "json"

class InventoryEventsProducer
  TOPIC = "inventory"

  def self.publish_inventory_reserved(order_payload)
    publish(event_type: "inventory.reserved", order_payload: order_payload)
  end

  def self.publish_inventory_out_of_stock(order_payload, reason: "insufficient_stock")
    publish(
      event_type: "inventory.out_of_stock",
      order_payload: order_payload,
      extra: { reason: reason }
    )
  end

  def self.publish(event_type:, order_payload:, extra: {})
    payload = {
      event_type: event_type,
      order_number: order_payload["order_number"],
      customer_id: order_payload["customer_id"],
      customer_email: order_payload["customer_email"],
      items: order_payload["items"],
      occurred_at: Time.current.iso8601
    }.merge(extra)

    Rails.logger.info(
      "[inventory_service][InventoryEventsProducer.publish] Producing event=#{event_type} " \
      "key=#{order_payload['order_number']} topic=#{TOPIC}"
    )
    Karafka.producer.produce_sync(
      topic: TOPIC,
      key: order_payload["order_number"],
      payload: payload.to_json
    )
  end
  private_class_method :publish
end
