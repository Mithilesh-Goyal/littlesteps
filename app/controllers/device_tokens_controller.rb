class DeviceTokensController < ApplicationController
  skip_before_action :verify_authenticity_token, only: :service_worker
  before_action :authenticate_user!, only: :create

  def create
    t = DeviceToken.find_or_initialize_by(token: params[:token].to_s)
    t.user = current_user
    t.platform = params[:platform].to_s.first(20)
    t.save ? head(:no_content) : head(:unprocessable_entity)
  end

  # Firebase web push needs a service worker at the site root.
  def service_worker
    cfg = ENV["FIREBASE_WEB_CONFIG"].presence || "{}"
    js = <<~JS
      importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js");
      importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js");
      const cfg = #{cfg};
      if (cfg.apiKey) { firebase.initializeApp(cfg); firebase.messaging(); }
    JS
    render plain: js, content_type: "application/javascript"
  end
end
