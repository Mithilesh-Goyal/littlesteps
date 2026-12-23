class Admin::NotificationsController < Admin::BaseController
  def index
    @sent = Notification.where(kind: "general").where("created_at > ?", 30.days.ago).order(created_at: :desc).limit(40)
    @push_ready = PushNotifier.configured?
  end

  def new; end

  def create
    title = params[:title].to_s.strip
    return redirect_to(new_admin_notification_path, alert: "Title is required.") if title.blank?
    users = case params[:audience]
    when "active_consultation" then User.where(id: Consultation.open_now.select(:user_id))
    when "with_children" then User.parents.where(id: Child.select(:user_id))
    else User.parents
    end.where(active: true)
    count = 0
    users.find_each do |u|
      Notification.deliver(u, title: title.first(120), body: params[:body].to_s.first(500), kind: "general", url: params[:url].to_s.start_with?("/") ? params[:url] : nil)
      count += 1
    end
    redirect_to admin_notifications_path, notice: "Notification sent to #{count} parents."
  end
end
