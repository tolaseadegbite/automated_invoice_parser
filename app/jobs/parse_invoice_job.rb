class ParseInvoiceJob < ApplicationJob
  queue_as :default

  discard_on RubyLLM::ConfigurationError, ActiveRecord::RecordNotFound

  def perform(invoice)
    InvoiceParserService.call(invoice)
  end
end
