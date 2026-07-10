class InvoicesController < ApplicationController
  def index
    @invoices = Invoice.ordered
  end

  def show
    @invoice = Invoice.find(params[:id])
  end

  def new
    @invoice = Invoice.new
  end

  def retry
    @invoice = Invoice.find(params[:id])
    @invoice.update!(status: "pending", error_message: nil)
    ParseInvoiceJob.perform_later(@invoice.id)
    redirect_to @invoice, notice: "Invoice re-submitted for parsing."
  end

  def create
    @invoice = Invoice.new(invoice_params)

    if @invoice.save
      ParseInvoiceJob.perform_later(@invoice.id)
      redirect_to @invoice, notice: "Invoice submitted for parsing."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def invoice_params
    params.expect(invoice: [ :raw_text ])
  end
end
