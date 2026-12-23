class Users::SessionsController < Devise::SessionsController
  layout "public"
  before_action :set_portal, only: [ :new, :create ]

  def create
    super do |user|
      if params[:portal] == "admin" && !user.admin?
        warden.logout
        warden.clear_strategies_cache!
        flash.delete(:notice)
        flash.now[:alert] = "That account does not have admin access."
        self.resource = resource_class.new(login: params.dig(:user, :login))
        return render :new, status: :unprocessable_entity
      end
    end
  end

  protected

  def set_portal
    @portal = params[:portal].to_s == "admin" ? "admin" : nil
  end

  def sign_in_params = params.fetch(:user, {}).permit(:login, :password, :remember_me)
  def auth_options = { scope: resource_name, recall: "users/sessions#new" }
end
