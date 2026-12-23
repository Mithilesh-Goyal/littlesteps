require "net/http"
require "json"
require "openssl"

# Thin Razorpay REST client. Credentials come ONLY from the environment:
#   RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET, RAZORPAY_WEBHOOK_SECRET
# Nothing here fakes a success: if keys are missing, `configured?` is false and checkout is disabled.
class RazorpayClient
  class Error < StandardError; end
  BASE = "https://api.razorpay.com/v1".freeze

  class << self
    def key_id = ENV["RAZORPAY_KEY_ID"].to_s
    def key_secret = ENV["RAZORPAY_KEY_SECRET"].to_s
    def webhook_secret = ENV["RAZORPAY_WEBHOOK_SECRET"].to_s
    def configured? = key_id.present? && key_secret.present?

    # Checkout callback signature: HMAC_SHA256(order_id + "|" + payment_id, key_secret)
    def valid_payment_signature?(order_id:, payment_id:, signature:)
      return false if key_secret.blank? || [ order_id, payment_id, signature ].any?(&:blank?)
      expected = OpenSSL::HMAC.hexdigest("SHA256", key_secret, "#{order_id}|#{payment_id}")
      ActiveSupport::SecurityUtils.secure_compare(expected, signature.to_s)
    end

    # Webhook signature: HMAC_SHA256(raw_body, webhook_secret)
    def valid_webhook_signature?(raw_body:, signature:)
      return false if webhook_secret.blank? || signature.blank?
      expected = OpenSSL::HMAC.hexdigest("SHA256", webhook_secret, raw_body)
      ActiveSupport::SecurityUtils.secure_compare(expected, signature.to_s)
    end

    def create_order(amount_paise:, receipt:, notes: {})
      post("/orders", amount: amount_paise, currency: "INR", receipt: receipt, notes: notes)
    end

    def refund(payment_id:, amount_paise:, notes: {})
      post("/payments/#{ERB::Util.url_encode(payment_id)}/refund", amount: amount_paise, notes: notes)
    end

    private

    def post(path, payload)
      raise Error, "Razorpay is not configured. Set RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET." unless configured?
      uri = URI("#{BASE}#{path}")
      req = Net::HTTP::Post.new(uri, "Content-Type" => "application/json")
      req.basic_auth(key_id, key_secret)
      req.body = payload.to_json
      res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 8, read_timeout: 15) { |h| h.request(req) }
      body = JSON.parse(res.body) rescue {}
      raise Error, body.dig("error", "description") || "Razorpay error (#{res.code})" unless res.is_a?(Net::HTTPSuccess)
      body
    rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, Errno::ECONNREFUSED => e
      raise Error, "Could not reach Razorpay: #{e.class}"
    end
  end
end
