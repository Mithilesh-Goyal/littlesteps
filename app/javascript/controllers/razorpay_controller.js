import { Controller } from "@hotwired/stimulus"
// Opens Razorpay Checkout for an order created on the server. The browser only reports the result;
// the server re-verifies the signature before unlocking anything.
export default class extends Controller {
  static targets = ["button", "message"]
  static values = { key: String, order: String, amount: Number, name: String, email: String, phone: String, description: String, verifyUrl: String, failUrl: String }

  connect() { if (typeof Razorpay === "undefined") this.say("Could not load the payment window. Check your connection and refresh.", true) }

  pay() {
    if (typeof Razorpay === "undefined") return this.say("Payment window unavailable. Refresh and try again.", true)
    this.buttonTarget.disabled = true
    const rzp = new Razorpay({
      key: this.keyValue, order_id: this.orderValue, amount: this.amountValue, currency: "INR",
      name: "LittleSteps", description: this.descriptionValue,
      prefill: { name: this.nameValue, email: this.emailValue, contact: this.phoneValue },
      theme: { color: "#2a9a89" },
      handler: (r) => this.verify(r),
      modal: { ondismiss: () => { this.buttonTarget.disabled = false; this.say("Payment window closed. You have not been charged.") } }
    })
    rzp.on("payment.failed", (r) => {
      this.post(this.failUrlValue, { razorpay_order_id: this.orderValue, reason: r.error?.description })
      this.say(r.error?.description || "Payment failed. Please try again.", true)
      this.buttonTarget.disabled = false
    })
    rzp.open()
  }

  async verify(r) {
    this.say("Verifying your payment…")
    const res = await this.post(this.verifyUrlValue, { razorpay_order_id: r.razorpay_order_id, razorpay_payment_id: r.razorpay_payment_id, razorpay_signature: r.razorpay_signature })
    const data = await res.json().catch(() => ({}))
    if (res.ok && data.ok) { window.location.href = data.redirect } else { this.say(data.error || "Verification failed.", true); this.buttonTarget.disabled = false }
  }

  post(url, body) {
    return fetch(url, { method: "POST", headers: { "Content-Type": "application/json", "Accept": "application/json", "X-CSRF-Token": document.querySelector("meta[name=csrf-token]").content }, body: JSON.stringify(body) })
  }

  say(text, error = false) { this.messageTarget.textContent = text; this.messageTarget.className = error ? "errors" : "hint" }
}
