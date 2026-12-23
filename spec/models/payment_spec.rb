require "rails_helper"

RSpec.describe Payment do
  let(:admin) { create(:admin) }
  let(:payment) { create(:payment) }

  before { admin }

  it "activates a consultation exactly once, even if completed twice (callback + webhook)" do
    c1 = payment.complete!(razorpay_payment_id: "pay_1", method: "upi")
    c2 = payment.reload.complete!(razorpay_payment_id: "pay_1", method: "upi")
    expect(c1).to eq(c2)
    expect(Consultation.count).to eq(1)
    expect(payment.reload).to have_attributes(status: "paid", invoice_number: a_string_starting_with("LS-"))
    expect(c1.expires_at).to be_within(1.minute).of(7.days.from_now)
  end

  it "notifies the parent and the admin" do
    payment.complete!(razorpay_payment_id: "pay_2")
    expect(payment.user.notifications.pluck(:kind)).to include("payment")
    expect(admin.notifications.pluck(:kind)).to include("consultation")
  end

  it "does not let a failure overwrite a paid payment" do
    payment.complete!(razorpay_payment_id: "pay_3")
    payment.fail!("late failure webhook")
    expect(payment.reload.status).to eq("paid")
  end

  it "applies coupon discounts and counts usage" do
    coupon = Coupon.create!(code: "SAVE20", percent_off: 20)
    pay = Payment.build_for(user: payment.user, package: payment.package, child: payment.child, coupon: coupon)
    expect(pay.amount_paise).to eq(15920)
    expect(pay.discount_paise).to eq(3980)
    pay.razorpay_order_id = "order_c"; pay.save!
    pay.complete!(razorpay_payment_id: "pay_c")
    expect(coupon.reload.uses_count).to eq(1)
  end

  it "marks refunded payments and closes the consultation" do
    c = payment.complete!(razorpay_payment_id: "pay_4")
    payment.mark_refunded!(refund_id: "rfnd_1", paise: 19900, reason: "test")
    expect(payment.reload.status).to eq("refunded")
    expect(c.reload.status).to eq("closed")
  end
end

RSpec.describe Coupon do
  it "rejects expired, exhausted and other users' referral coupons" do
    u = create(:user); other = create(:user)
    expect(Coupon.new(code: "A1B", percent_off: 10, active: true).usable_by?(u)).to be true
    expect(Coupon.new(code: "A1B", percent_off: 10, active: true, expires_at: 1.day.ago).usable_by?(u)).to be false
    expect(Coupon.new(code: "A1B", percent_off: 10, active: true, max_uses: 1, uses_count: 1).usable_by?(u)).to be false
    expect(Coupon.new(code: "A1B", percent_off: 10, active: true, owner: other).usable_by?(u)).to be false
  end
end
