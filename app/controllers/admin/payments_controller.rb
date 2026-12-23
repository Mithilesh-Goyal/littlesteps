class Admin::PaymentsController < Admin::BaseController
  def index
    scope = Payment.includes(:package, :user).newest
    scope = scope.where(status: params[:status]) if Payment::STATUSES.include?(params[:status])
    @payments, @page = paginate_info(scope)
    @gateway_ready = RazorpayClient.configured?
  end

  def show = @payment = Payment.find(params[:id])

  def refund
    p = Payment.find(params[:id])
    return redirect_to(admin_payment_path(p), alert: "This payment can't be refunded.") unless p.refundable?
    reason = params[:reason].to_s.strip.first(200).presence || "Refund requested"
    paise = params[:amount_rupees].present? ? (BigDecimal(params[:amount_rupees].to_s) * 100).to_i : p.amount_paise
    return redirect_to(admin_payment_path(p), alert: "Refund amount must be between ₹1 and ₹#{p.amount_rupees}.") unless paise.between?(100, p.amount_paise)
    res = RazorpayClient.refund(payment_id: p.razorpay_payment_id, amount_paise: paise, notes: { reason: reason })
    p.mark_refunded!(refund_id: res["id"], paise: paise, reason: reason)
    redirect_to admin_payment_path(p), notice: "Refund of ₹#{paise / 100.0} initiated with Razorpay."
  rescue RazorpayClient::Error, ArgumentError => e
    redirect_to admin_payment_path(p), alert: "Refund failed: #{e.message}"
  end
end
