class Users::RegistrationsController < Devise::RegistrationsController
  layout "public"
  before_action :remember_referral, only: :new

  def create
    build_resource(sign_up_params)
    resource.referred_by = User.find_by(referral_code: (params[:referral_code].presence || session[:referral_code]).to_s.strip.upcase)
    resource.locale = session[:locale] if session[:locale].in?(%w[en hi])
    resource.role = "parent"
    resource.save
    yield resource if block_given?
    if resource.persisted?
      sign_up(resource_name, resource)
      Notification.deliver(resource, title: "Welcome to LittleSteps 🌱", body: "Add your child's profile to get age-specific guidance.", kind: "general", url: "/child/new", push: false)
      respond_with resource, location: new_child_path
    else
      clean_up_passwords resource
      render :new, status: :unprocessable_entity
    end
  end

  private

  def remember_referral
    session[:referral_code] = params[:ref] if params[:ref].present?
  end
end
