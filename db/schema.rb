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

ActiveRecord::Schema[8.0].define(version: 2025_11_12_231249) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "currency_snapshots", force: :cascade do |t|
    t.string "currency_code", null: false
    t.decimal "rate", precision: 15, scale: 6, null: false
    t.string "base_currency", default: "USD", null: false
    t.bigint "upload_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["currency_code"], name: "index_currency_snapshots_on_currency_code"
    t.index ["upload_id", "currency_code"], name: "index_currency_snapshots_on_upload_id_and_currency_code", unique: true
    t.index ["upload_id"], name: "index_currency_snapshots_on_upload_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.string "sku", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.date "expiration_date", null: false
    t.bigint "upload_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expiration_date"], name: "index_products_on_expiration_date"
    t.index ["sku", "upload_id"], name: "index_products_on_sku_and_upload_id", unique: true
    t.index ["sku"], name: "index_products_on_sku"
    t.index ["upload_id"], name: "index_products_on_upload_id"
  end

  create_table "uploads", force: :cascade do |t|
    t.string "filename", null: false
    t.string "status", default: "pending", null: false
    t.integer "processed_rows", default: 0
    t.text "error_logs", default: [], array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_uploads_on_status"
  end

  add_foreign_key "currency_snapshots", "uploads"
  add_foreign_key "products", "uploads"
end
