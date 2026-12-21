class CreateInventoryReservations < ActiveRecord::Migration[8.1]
  def change
    create_table :inventory_reservations do |t|
      t.string :order_number
      t.string :sku
      t.integer :quantity
      t.string :status, null: false, default: "reserved"
      t.datetime :expires_at

      t.timestamps
    end
    add_index :inventory_reservations, :order_number
    add_index :inventory_reservations, [ :order_number, :sku ], unique: true
  end
end
