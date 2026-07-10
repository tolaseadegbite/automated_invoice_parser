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
  string :issue_date
  string :due_date
  string :notes
  array :line_items, of: LineItemSchema
end
