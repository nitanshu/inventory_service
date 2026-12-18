# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_18_084821) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "inventory_items", force: :cascade do |t|
    t.string "sku"
    t.string "warehouse_code"
    t.integer "available_quantity", default: 0, null: false
    t.integer "reserved_quantity", default: 0, null: false
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["sku"], name: "index_inventory_items_on_sku", unique: true
  end

  create_table "inventory_reservations", force: :cascade do |t|
    t.string "order_number"
    t.string "sku"
    t.integer "quantity"
    t.string "status", default: "reserved", null: false
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_number", "sku"], name: "index_inventory_reservations_on_order_number_and_sku", unique: true
    t.index ["order_number"], name: "index_inventory_reservations_on_order_number"
  end
end
