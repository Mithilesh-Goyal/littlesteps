class Admin::ReportsController < Admin::BaseController
  def index
    months = (0..11).map { |i| Time.current.beginning_of_month - i.months }.reverse
    paid = Payment.successful
    @series = months.map do |m|
      range = m..m.end_of_month
      { label: m.strftime("%b %y"), signups: User.parents.where(created_at: range).count,
        revenue: paid.where(paid_at: range).sum(:amount_paise) / 100, consultations: Consultation.where(created_at: range).count }
    end
    @by_package = Package.left_joins(:payments).where(payments: { status: "paid" }).group("packages.name").sum("payments.amount_paise")
    @avg_rating = Review.approved.average(:rating)&.round(2)
    @top_articles = Article.published.order(views_count: :desc).limit(8)
    @by_age = Child.all.group_by { |c| c.age_group[:key] }.transform_values(&:size)
    @refunds = Payment.where(status: "refunded").sum(:refunded_paise)
  end
end
