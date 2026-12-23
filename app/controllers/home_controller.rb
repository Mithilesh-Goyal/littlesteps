class HomeController < ApplicationController
  before_action :require_parent!, if: -> { user_signed_in? }
  layout :pick_layout

  def index
    return redirect_to(admin_root_path) if current_user&.admin?
    return render_landing unless user_signed_in?

    @child = current_child
    @month = @child&.age_months || 12
    @tip = DailyTip.for_today("tip", @month)
    @food_tip = DailyTip.for_today("food", @month)
    @care_tip = DailyTip.for_today("care", @month)
    @activity_tip = DailyTip.for_today("activity", @month)
    @expert_tip = DailyTip.for_today("expert", @month)
    @categories = Category.ordered.limit(100).group_by(&:group_key)
    @recommended = Article.published.where.not(kind: "video").for_month(@month).newest.limit(6)
    @videos = Article.published.where(kind: "video").for_month(@month).newest.limit(4)
    @trending = Article.trending.limit(4)
    @food_picks = Recipe.published.for_month(@month).order(:id).limit(4)
    @consultation = current_user.consultations.open_now.newest.first
    @reminders = build_reminders
  end

  private

  def pick_layout = user_signed_in? ? "application" : "public"

  def render_landing
    @packages = Package.active
    @reviews = Review.approved.includes(:user).order(created_at: :desc).limit(3)
    render :landing
  end

  def build_reminders
    list = []
    current_user.children.each do |c|
      c.vaccinations.pending.where("due_on <= ?", Date.current + 14).limit(2).each do |v|
        list << { icon: "💉", text: "#{c.name}: #{v.name} #{v.overdue? ? 'was due' : 'due'} #{v.due_on.strftime('%d %b')}", url: child_vaccinations_path(c), tone: v.overdue? ? "warn" : "info" }
      end
      c.child_logs.of_kind("doctor").where(logged_at: Time.current..3.days.from_now).each do |l|
        list << { icon: "🩺", text: "#{c.name}: #{l.title} on #{l.logged_at.strftime('%d %b, %I:%M %p')}", url: child_logs_path(c, kind: "doctor"), tone: "info" }
      end
    end
    if (c = current_user.consultations.open_now.where("expires_at <= ?", 3.days.from_now).first)
      list << { icon: "⏳", text: "Your consultation ends #{c.expires_at.strftime('%d %b')}", url: chat_path(c), tone: "warn" }
    end
    list.first(4)
  end
end
