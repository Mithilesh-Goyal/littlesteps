class WebhooksController < ActionController::Base
  skip_forgery_protection

  def razorpay
    raw = request.raw_post
    unless RazorpayClient.valid_webhook_signature?(raw_body: raw, signature: request.headers["X-Razorpay-Signature"])
      return head :bad_request
    end
    event = JSON.parse(raw)
    entity = event.dig("payload", "payment", "entity") || {}
    case event["event"]
    when "payment.captured", "order.paid"
      payment = Payment.find_by(razorpay_order_id: entity["order_id"] || event.dig("payload", "order", "entity", "id"))
      payment&.complete!(razorpay_payment_id: entity["id"], method: entity["method"]) if payment && amount_matches?(payment, entity)
    when "payment.failed"
      Payment.find_by(razorpay_order_id: entity["order_id"])&.fail!(entity["error_description"])
    when "refund.processed"
      refund = event.dig("payload", "refund", "entity") || {}
      payment = Payment.find_by(razorpay_payment_id: refund["payment_id"])
      payment&.mark_refunded!(refund_id: refund["id"], paise: refund["amount"], reason: "Processed by Razorpay") unless payment&.status == "refunded"
    end
    head :ok
  rescue JSON::ParserError
    head :bad_request
  end

  private

  def amount_matches?(payment, entity) = entity["amount"].nil? || entity["amount"].to_i == payment.amount_paise
end
