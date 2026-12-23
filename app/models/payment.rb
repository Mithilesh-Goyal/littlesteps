class Payment < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :package
  belongs_to :child, optional: true
  belongs_to :coupon, optional: true
  has_one :consultation, dependent: :restrict_with_error

  STATUSES = %w[created paid failed refunded].freeze
  validates :status, inclusion: { in: STATUSES }
  validates :amount_paise, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :paid, -> { where(status: %w[paid refunded]) }
  scope :successful, -> { where(status: "paid") }
  scope :newest, -> { order(created_at: :desc) }

  def self.build_for(user:, package:, child: nil, coupon: nil)
    discount = coupon ? coupon.discount_for(package.price_paise) : 0
    new(user: user, package: package, child: child, coupon: coupon,
        amount_paise: package.price_paise - discount, discount_paise: discount,
        buyer_name: user.name, buyer_email: user.email, buyer_phone: user.phone)
  end

  def free? = amount_paise.zero?
  def amount_rupees = amount_paise / 100.0

  # Idempotent: safe to call from the browser callback and the webhook.
  def complete!(razorpay_payment_id: nil, method: nil)
    with_lock do
      return consultation if status == "paid" && consultation

      update!(status: "paid", razorpay_payment_id: razorpay_payment_id, method: method || (free? ? "coupon" : nil),
              paid_at: Time.current, failure_reason: nil, invoice_number: invoice_number || next_invoice_number)
      coupon&.increment!(:uses_count)
      c = Consultation.create!(user: user, child: child, package: package, payment: self,
                               starts_at: Time.current, expires_at: package.validity_days.days.from_now)
      Message.create!(consultation: c, sender: user, kind: "system", body: "Consultation started. Describe your child's concern and the expert will reply here.")
      Notification.deliver(user, title: "Payment confirmed", body: "#{package.name} is active for #{package.validity_days} days. Your chat is unlocked.",
                           kind: "payment", url: "/chat/#{c.id}")
      User.admins.find_each do |a|
        Notification.deliver(a, title: "New paid consultation", body: "#{user.name} bought #{package.name}.", kind: "consultation", url: "/admin/chats/#{c.id}")
      end
      c
    end
  end

  def fail!(reason)
    return if status == "paid"
    update!(status: "failed", failure_reason: reason.to_s.first(200))
  end

  def refundable? = status == "paid" && !free? && razorpay_payment_id.present?

  def mark_refunded!(refund_id:, paise:, reason:)
    with_lock do
      update!(status: "refunded", razorpay_refund_id: refund_id, refunded_paise: paise, refunded_at: Time.current, refund_reason: reason)
      consultation&.close!(by: nil, reason: "refunded")
      Notification.deliver(user, title: "Refund initiated", body: "₹#{format('%.2f', paise / 100.0)} will be returned to your original payment method.", kind: "payment", url: "/payments") if user
    end
  end

  private

  def next_invoice_number
    seq = Payment.where.not(invoice_number: nil).count + 1
    "LS-#{Time.current.year}-#{seq.to_s.rjust(6, '0')}"
  end
end
