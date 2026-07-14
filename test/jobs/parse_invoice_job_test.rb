require "test_helper"

class ParseInvoiceJobTest < ActiveJob::TestCase
  test "enqueues job with correct invoice" do
    invoice = Invoice.create!(raw_text: "test")

    assert_enqueued_with(job: ParseInvoiceJob) do
      ParseInvoiceJob.perform_later(invoice)
    end
  end

  test "performs job by delegating to service" do
    invoice = Invoice.create!(raw_text: "test")
    called_with = nil

    original = InvoiceParserService.method(:call)
    InvoiceParserService.define_singleton_method(:call) { |inv| called_with = inv }

    ParseInvoiceJob.perform_now(invoice)

    assert_equal invoice.id, called_with.id
  ensure
    InvoiceParserService.define_singleton_method(:call, original)
  end
end
