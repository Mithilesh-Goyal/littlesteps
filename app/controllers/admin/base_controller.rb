class Admin::BaseController < ApplicationController
  layout "admin"
  before_action :require_admin!

  private

  def require_admin!
    authenticate_user!
    return if current_user.admin?
    redirect_to root_path, alert: "You do not have access to that page."
  end
end
