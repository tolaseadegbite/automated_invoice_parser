class InvoiceSchema < RubyLLM::Schema
  string :invoice_number
  string :vendor_name
  string :vendor_address
  string :customer_name
  string :customer_address
  number :subtotal
  number :tax_amount
  number :total_amount
  string :currency
  string :issue_date, description: "Issue date in YYYY-MM-DD format"
  string :due_date, description: "Due date in YYYY-MM-DD format"
  string :notes
  array :line_items, of: LineItemSchema
end
