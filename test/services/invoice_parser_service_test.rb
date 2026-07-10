require "test_helper"
require "ostruct"

class InvoiceParserServiceTest < ActiveSupport::TestCase
  setup do
    @invoice = Invoice.create!(raw_text: "INVOICE #123\nVendor: Acme Corp\nTotal: $1,000.00")
  end

  test "parses invoice successfully" do
    parsed_data = {
      "invoice_number" => "123",
      "vendor_name" => "Acme Corp",
      "subtotal" => 900.0,
      "tax_amount" => 100.0,
      "total_amount" => 1000.0,
      "currency" => "USD",
      "line_items" => [
        { "description" => "Widgets", "quantity" => 5, "unit_price" => 180.0, "line_total" => 900.0 }
      ]
    }

    response = OpenStruct.new(content: parsed_data)
    chat = build_chat { |*| response }

    InvoiceParserService.call(@invoice, chat: chat)

    @invoice.reload
    assert_equal "parsed", @invoice.status
    assert_equal "Acme Corp", @invoice.vendor_name
    assert_equal 1000.0, @invoice.total_amount.to_f
    assert_equal 1, @invoice.line_items.length
  end

  test "marks invoice as failed on LLM error" do
    chat = build_chat { |*| raise RubyLLM::Error, "API unavailable" }

    assert_raises RubyLLM::Error do
      InvoiceParserService.call(@invoice, chat: chat)
    end

    @invoice.reload
    assert_equal "failed", @invoice.status
    assert_equal "API unavailable", @invoice.error_message
  end

  test "marks invoice as failed on empty response" do
    response = OpenStruct.new(content: nil)
    chat = build_chat { |*| response }

    assert_raises InvoiceParserService::ParsingError do
      InvoiceParserService.call(@invoice, chat: chat)
    end

    @invoice.reload
    assert_equal "failed", @invoice.status
  end

  private

  def build_chat(&ask_block)
    chat = Object.new
    chat.define_singleton_method(:with_schema) { |_| chat }
    chat.define_singleton_method(:ask, &ask_block)
    chat
  end
end
