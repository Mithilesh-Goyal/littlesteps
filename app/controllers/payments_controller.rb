class PaymentsController < ApplicationController
  before_action :require_parent!
  def index = @payments = current_user.payments.includes(:package).newest
  def show
    @payment = current_user.payments.where(status: %w[paid refunded]).find(params[:id])
    render layout: "print"
  end
end
