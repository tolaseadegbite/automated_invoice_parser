class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.text :raw_text, null: false
      t.string :status, null: false, default: "pending"
      t.string :invoice_number
      t.string :vendor_name
      t.text :vendor_address
      t.string :customer_name
      t.text :customer_address
      t.decimal :subtotal, precision: 12, scale: 2
      t.decimal :tax_amount, precision: 12, scale: 2
      t.decimal :total_amount, precision: 12, scale: 2
      t.string :currency, default: "USD"
      t.date :issue_date
      t.date :due_date
      t.text :notes
      t.jsonb :line_items, default: []
      t.text :error_message

      t.timestamps
    end

    add_index :invoices, :status
    add_index :invoices, :invoice_number, unique: true, where: "invoice_number IS NOT NULL"
  end
end
