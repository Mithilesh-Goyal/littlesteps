class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  def google_oauth2
    user = User.from_omniauth(request.env["omniauth.auth"])
    if user&.persisted? && user.active_for_authentication?
      sign_in_and_redirect user, event: :authentication
    else
      redirect_to new_user_session_path, alert: user&.persisted? ? "This account has been deactivated." : "Google sign-in failed. Please try again or use email."
    end
  end

  def failure = redirect_to(new_user_session_path, alert: "Google sign-in was cancelled or failed.")
end
