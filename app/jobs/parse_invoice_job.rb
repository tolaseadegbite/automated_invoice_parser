class ParseInvoiceJob < ApplicationJob
  queue_as :default

  discard_on RubyLLM::ConfigurationError

  def perform(invoice_id)
    InvoiceParserService.call(Invoice.find(invoice_id))
  end
end
