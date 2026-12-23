class NotificationsController < ApplicationController
  layout -> { current_user&.admin? ? "admin" : "application" }
  before_action :authenticate_user!

  def index
    @notifications, @page = paginate_info(current_user.notifications.newest, per: 30)
  end

  def read
    n = current_user.notifications.find(params[:id])
    n.update(read_at: Time.current) if n.unread?
    redirect_to(n.url.present? && n.url.start_with?("/") ? n.url : notifications_path)
  end

  def read_all
    current_user.notifications.unread.update_all(read_at: Time.current)
    redirect_to notifications_path
  end
end
