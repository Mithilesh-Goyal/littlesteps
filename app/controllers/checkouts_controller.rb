class CheckoutsController < ApplicationController
  before_action :require_parent!
  before_action :set_package, only: [ :new, :create ]

  def new
    return redirect_to(new_child_path, notice: "Add your child's profile first so the expert has the right context.") if current_user.children.empty?
    @coupon = lookup_coupon(params[:coupon_code])
    @payment = Payment.build_for(user: current_user, package: @package, coupon: @coupon)
    flash.now[:alert] = coupon_error(params[:coupon_code]) if params[:coupon_code].present? && @coupon.nil?
  end

  def create
    child = current_user.children.find_by(id: params[:child_id])
    return redirect_to(new_checkout_path(package_id: @package.id), alert: "Please choose which child this consultation is for.") unless child

    coupon = lookup_coupon(params[:coupon_code])
    if params[:coupon_code].present? && coupon.nil?
      return redirect_to(new_checkout_path(package_id: @package.id), alert: coupon_error(params[:coupon_code]))
    end

    @payment = Payment.build_for(user: current_user, package: @package, child: child, coupon: coupon)

    if @payment.free?
      @payment.save!
      consultation = @payment.complete!(method: "coupon")
      return redirect_to(chat_path(consultation), notice: "Consultation unlocked using your coupon.")
    end

    unless RazorpayClient.configured?
      return redirect_to(new_checkout_path(package_id: @package.id), alert: "Online payments are not enabled yet. Please contact support — nothing was charged.")
    end

    order = RazorpayClient.create_order(amount_paise: @payment.amount_paise, receipt: "ls-#{SecureRandom.hex(6)}",
                                        notes: { user_id: current_user.id, package_id: @package.id })
    @payment.razorpay_order_id = order["id"]
    @payment.save!
    @razorpay_key = RazorpayClient.key_id
  rescue RazorpayClient::Error => e
    Rails.logger.error("[razorpay] #{e.message}")
    redirect_to new_checkout_path(package_id: @package.id), alert: "We couldn't start the payment: #{e.message}. Nothing was charged."
  end

  # Browser callback after Razorpay Checkout. The signature is verified on the server; the client is never trusted.
  def verify
    payment = current_user.payments.find_by(razorpay_order_id: params[:razorpay_order_id])
    unless payment
      return render json: { ok: false, error: "Unknown order" }, status: :not_found
    end
    ok = RazorpayClient.valid_payment_signature?(order_id: payment.razorpay_order_id, payment_id: params[:razorpay_payment_id], signature: params[:razorpay_signature])
    unless ok
      payment.fail!("Signature verification failed")
      return render json: { ok: false, error: "Payment could not be verified. If money was debited it will be auto-refunded by your bank, or contact support." }, status: :unprocessable_entity
    end
    consultation = payment.complete!(razorpay_payment_id: params[:razorpay_payment_id], method: params[:method].presence)
    render json: { ok: true, redirect: chat_path(consultation) }
  end

  def failed
    payment = current_user.payments.find_by(razorpay_order_id: params[:razorpay_order_id])
    payment&.fail!(params[:reason].presence || "Payment failed or cancelled")
    render json: { ok: true }
  end

  private

  def set_package = @package = Package.active.find(params[:package_id])

  def lookup_coupon(code)
    return nil if code.blank?
    c = Coupon.find_by(code: code.to_s.strip.upcase)
    c if c&.usable_by?(current_user)
  end

  def coupon_error(_code) = "That coupon code isn't valid for your account."
end
