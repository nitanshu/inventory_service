require "json"

class InventoryEventsProducer
  TOPIC = "inventory"

  def self.publish(event_type:, order_payload:)
    payload = {
      event_type: event_type,
      order_number: order_payload["order_number"],
      customer_id: order_payload["customer_id"],
      customer_email: order_payload["customer_email"],
      items: order_payload["items"],
      occurred_at: Time.current.iso8601
    }

    Karafka.producer.produce_sync(
      topic: TOPIC,
      key: order_payload["order_number"],
      payload: payload.to_json
    )
  end
end
