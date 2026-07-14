class InvoiceParserService
  class ParsingError < StandardError; end

  def self.call(invoice, chat: nil)
    new(invoice, chat: chat).call
  end

  def initialize(invoice, chat: nil)
    @invoice = invoice
    @chat = chat
  end

  def call
    @invoice.parsing!

    response = chat.with_schema(InvoiceSchema).ask(format_prompt(@invoice.raw_text))
    parsed = response.content
    raise ParsingError, "Empty response from LLM" if parsed.blank?

    @invoice.update!(
      status: "parsed",
      invoice_number: parsed["invoice_number"].presence,
      vendor_name: parsed["vendor_name"],
      vendor_address: parsed["vendor_address"],
      customer_name: parsed["customer_name"],
      customer_address: parsed["customer_address"],
      subtotal: parsed["subtotal"],
      tax_amount: parsed["tax_amount"],
      total_amount: parsed["total_amount"],
      currency: parsed["currency"] || "USD",
      issue_date: parsed["issue_date"].presence,
      due_date: parsed["due_date"].presence,
      notes: parsed["notes"],
      line_items: parsed["line_items"] || []
    )
  rescue RubyLLM::Error, RubyLLM::ConfigurationError => e
    @invoice.reload.update!(status: "failed", error_message: e.message)
    raise e
  rescue ActiveRecord::ActiveRecordError, ParsingError => e
    @invoice.reload.update!(status: "failed", error_message: e.message)
  end

  private

  def chat
    @chat || RubyLLM.chat(model: "gemini-3.1-flash-lite")
  end

  def format_prompt(raw_text)
    <<~PROMPT.strip
      You are an invoice extraction assistant.
      Extract structured invoice data from the following raw text.
      Return ONLY valid JSON matching the provided schema.
      If a field is not present in the text, omit it or use null.
      Rules:
      1. Always normalize and return dates in YYYY-MM-DD format.
      2. If the due date is not explicitly written, but payment terms are provided (e.g., "Net 30"), calculate the due date relative to the issue date.

      Raw invoice text:
      #{raw_text}
    PROMPT
  end
end
