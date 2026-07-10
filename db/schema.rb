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

ActiveRecord::Schema[8.1].define(version: 2026_07_10_051023) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "invoices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "currency", default: "USD"
    t.text "customer_address"
    t.string "customer_name"
    t.date "due_date"
    t.text "error_message"
    t.string "invoice_number"
    t.date "issue_date"
    t.jsonb "line_items", default: []
    t.text "notes"
    t.text "raw_text", null: false
    t.string "status", default: "pending", null: false
    t.decimal "subtotal", precision: 12, scale: 2
    t.decimal "tax_amount", precision: 12, scale: 2
    t.decimal "total_amount", precision: 12, scale: 2
    t.datetime "updated_at", null: false
    t.text "vendor_address"
    t.string "vendor_name"
    t.index ["invoice_number"], name: "index_invoices_on_invoice_number", unique: true, where: "(invoice_number IS NOT NULL)"
    t.index ["status"], name: "index_invoices_on_status"
  end
end
