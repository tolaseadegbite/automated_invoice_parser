require "test_helper"

class InvoicesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get invoices_url
    assert_response :success
  end

  test "should get new" do
    get new_invoice_url
    assert_response :success
  end

  test "should create invoice and enqueue job" do
    assert_enqueued_with(job: ParseInvoiceJob) do
      post invoices_url, params: { invoice: { raw_text: "INVOICE #1\nTotal: $100" } }
    end

    invoice = Invoice.last
    assert_redirected_to invoice_url(invoice)
    assert_equal "pending", invoice.status
  end

  test "should not create invalid invoice" do
    assert_no_enqueued_jobs do
      post invoices_url, params: { invoice: { raw_text: "" } }
    end

    assert_response :unprocessable_entity
  end

  test "should show invoice" do
    invoice = invoices(:parsed_one)
    get invoice_url(invoice)
    assert_response :success
  end

  test "should retry failed invoice" do
    invoice = invoices(:failed_one)

    assert_enqueued_with(job: ParseInvoiceJob) do
      post retry_invoice_url(invoice)
    end

    invoice.reload
    assert_equal "pending", invoice.status
    assert_nil invoice.error_message
    assert_redirected_to invoice_url(invoice)
  end

  test "should retry pending invoice" do
    invoice = invoices(:pending_one)

    assert_enqueued_with(job: ParseInvoiceJob) do
      post retry_invoice_url(invoice)
    end

    assert_equal "pending", invoice.reload.status
    assert_redirected_to invoice_url(invoice)
  end
end
