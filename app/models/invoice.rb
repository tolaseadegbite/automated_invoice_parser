class Invoice < ApplicationRecord
  # include Turbo::Broadcastable

  validates :raw_text, presence: true
  validates :invoice_number, uniqueness: true, allow_nil: true

  enum :status, {
    pending: "pending",
    parsing: "parsing",
    parsed: "parsed",
    failed: "failed"
  }, default: :pending

  scope :ordered, -> { order(created_at: :desc) }

  after_update_commit :broadcast_status_change,
    if: -> { saved_change_to_status? && (parsed? || failed?) }

  def line_items
    self[:line_items] || []
  end

  private

  def broadcast_status_change
    broadcast_replace_to self
  end
end
