class Admin::DashboardController < Admin::BaseController
  def index
    paid = Payment.successful
    @stats = {
      users: User.parents.count,
      active_users: User.parents.active_recently.count,
      children: Child.count,
      active_consultations: Consultation.open_now.count,
      pending: Consultation.open_now.select(&:pending_reply?).size,
      completed: Consultation.completed.count,
      revenue: paid.sum(:amount_paise),
      monthly_revenue: paid.where(paid_at: Time.current.beginning_of_month..).sum(:amount_paise)
    }
    @pending_chats = Consultation.open_now.includes(:user, :child, :package).newest.select(&:pending_reply?).first(6)
    @recent_payments = Payment.newest.includes(:package, :user).limit(6)
    @deletions = User.where.not(deletion_requested_at: nil).where(anonymized_at: nil)
    @months = (0..5).map { |i| Time.current.beginning_of_month - i.months }.reverse
    @revenue_series = @months.map { |m| [ m.strftime("%b"), paid.where(paid_at: m..m.end_of_month).sum(:amount_paise) / 100 ] }
  end
end
