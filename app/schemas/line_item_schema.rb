class LineItemSchema < RubyLLM::Schema
  string :description
  integer :quantity
  number :unit_price
  number :line_total
end
