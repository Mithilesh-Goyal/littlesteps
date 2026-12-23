require "rails_helper"

RSpec.describe "Payments", type: :request do
  let(:user) { create(:user) }
  let!(:admin) { create(:admin) }
  let(:child) { create(:child, user: user) }
  let(:package) { create(:package, price_paise: 19900) }
  let(:secret) { "test_secret_value" }

  before { sign_in user }

  describe "checkout without gateway keys" do
    it "refuses to start a paid checkout and creates no consultation" do
      allow(RazorpayClient).to receive(:configured?).and_return(false)
      post checkout_path, params: { package_id: package.id, child_id: child.id }
      expect(response).to redirect_to(new_checkout_path(package_id: package.id))
      expect(flash[:alert]).to match(/not enabled/)
      expect(Consultation.count).to eq(0)
    end
  end

  describe "checkout with gateway" do
    before do
      allow(RazorpayClient).to receive(:configured?).and_return(true)
      allow(RazorpayClient).to receive(:key_id).and_return("rzp_test_x")
      allow(RazorpayClient).to receive(:create_order).and_return({ "id" => "order_ABC" })
    end

    it "creates a pending payment with a server-created order" do
      post checkout_path, params: { package_id: package.id, child_id: child.id }
      expect(response).to have_http_status(:ok)
      pay = Payment.last
      expect(pay).to have_attributes(status: "created", razorpay_order_id: "order_ABC", amount_paise: 19900)
      expect(Consultation.count).to eq(0)
    end

    it "uses the server-side price after a coupon, never a client amount" do
      Coupon.create!(code: "HALF", percent_off: 50)
      post checkout_path, params: { package_id: package.id, child_id: child.id, coupon_code: "half", amount: 1 }
      expect(RazorpayClient).to have_received(:create_order).with(hash_including(amount_paise: 9950))
    end

    it "unlocks the chat only after a valid signature" do
      allow(RazorpayClient).to receive(:key_secret).and_return(secret)
      pay = create(:payment, user: user, child: child, package: package, razorpay_order_id: "order_V1")
      sig = OpenSSL::HMAC.hexdigest("SHA256", secret, "order_V1|pay_V1")
      post verify_checkout_path, params: { razorpay_order_id: "order_V1", razorpay_payment_id: "pay_V1", razorpay_signature: sig }
      expect(response.parsed_body).to include("ok" => true)
      expect(pay.reload.status).to eq("paid")
      expect(user.consultations.count).to eq(1)
    end

    it "rejects a forged signature" do
      allow(RazorpayClient).to receive(:key_secret).and_return(secret)
      pay = create(:payment, user: user, child: child, package: package, razorpay_order_id: "order_F1")
      post verify_checkout_path, params: { razorpay_order_id: "order_F1", razorpay_payment_id: "pay_F1", razorpay_signature: "deadbeef" }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(pay.reload.status).to eq("failed")
      expect(Consultation.count).to eq(0)
    end

    it "cannot verify another user's order" do
      other = create(:payment, razorpay_order_id: "order_O1")
      post verify_checkout_path, params: { razorpay_order_id: other.razorpay_order_id, razorpay_payment_id: "p", razorpay_signature: "s" }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "free coupon" do
    it "unlocks directly when the coupon makes the total zero" do
      Coupon.create!(code: "FREE100", percent_off: 100)
      post checkout_path, params: { package_id: package.id, child_id: child.id, coupon_code: "FREE100" }
      expect(response).to redirect_to(chat_path(Consultation.last))
      expect(Payment.last).to have_attributes(status: "paid", method: "coupon", amount_paise: 0)
    end
  end
end

RSpec.describe "Razorpay webhook", type: :request do
  let(:secret) { "whsec_test" }
  before { allow(RazorpayClient).to receive(:webhook_secret).and_return(secret) }

  def post_event(body, sig: nil)
    raw = body.to_json
    sig ||= OpenSSL::HMAC.hexdigest("SHA256", secret, raw)
    post "/webhooks/razorpay", params: raw, headers: { "CONTENT_TYPE" => "application/json", "X-Razorpay-Signature" => sig }
  end

  it "rejects bad signatures" do
    post_event({ event: "payment.captured" }, sig: "nope")
    expect(response).to have_http_status(:bad_request)
  end

  it "activates a consultation on payment.captured, idempotently" do
    create(:admin)
    pay = create(:payment, razorpay_order_id: "order_W1", amount_paise: 19900)
    evt = { event: "payment.captured", payload: { payment: { entity: { id: "pay_W1", order_id: "order_W1", amount: 19900, method: "upi" } } } }
    2.times { post_event(evt) }
    expect(response).to have_http_status(:ok)
    expect(pay.reload.status).to eq("paid")
    expect(Consultation.count).to eq(1)
  end

  it "ignores captured events whose amount doesn't match the order" do
    pay = create(:payment, razorpay_order_id: "order_W2", amount_paise: 19900)
    post_event({ event: "payment.captured", payload: { payment: { entity: { id: "pay_W2", order_id: "order_W2", amount: 100 } } } })
    expect(pay.reload.status).to eq("created")
  end
end
