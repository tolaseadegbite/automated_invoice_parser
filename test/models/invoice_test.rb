require "test_helper"

class InvoiceTest < ActiveSupport::TestCase
  test "valid with raw_text" do
    invoice = Invoice.new(raw_text: "INVOICE #123")
    assert invoice.valid?
  end

  test "invalid without raw_text" do
    invoice = Invoice.new(raw_text: nil)
    assert_not invoice.valid?
    assert_includes invoice.errors[:raw_text], "can't be blank"
  end

  test "status defaults to pending" do
    invoice = Invoice.create!(raw_text: "test")
    assert_equal "pending", invoice.status
  end

  test "validates status inclusion" do
    assert_raises(ArgumentError) do
      Invoice.new(raw_text: "test", status: "invalid")
    end
  end

  test "validates invoice_number uniqueness" do
    Invoice.create!(raw_text: "test", invoice_number: "INV-001")
    duplicate = Invoice.new(raw_text: "test", invoice_number: "INV-001")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:invoice_number], "has already been taken"
  end

  test "parsed? returns true when status is parsed" do
    invoice = invoices(:parsed_one)
    assert invoice.parsed?
  end

  test "pending? returns true when status is pending" do
    invoice = invoices(:pending_one)
    assert invoice.pending?
  end

  test "failed? returns true when status is failed" do
    invoice = invoices(:failed_one)
    assert invoice.failed?
  end

  test "line_items defaults to empty array" do
    invoice = Invoice.create!(raw_text: "test")
    assert_equal [], invoice.line_items
  end
end
