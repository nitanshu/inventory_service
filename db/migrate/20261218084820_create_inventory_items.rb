class CreateInventoryItems < ActiveRecord::Migration[8.1]
  def change
    create_table :inventory_items do |t|
      t.string :sku
      t.string :warehouse_code
      t.integer :available_quantity, null: false, default: 0
      t.integer :reserved_quantity, null: false, default: 0
      t.string :status, null: false, default: "active"

      t.timestamps
    end
    add_index :inventory_items, :sku, unique: true
  end
end
