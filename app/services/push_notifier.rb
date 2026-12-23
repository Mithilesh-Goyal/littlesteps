require "net/http"
require "json"

# Firebase Cloud Messaging (HTTP v1). Needs a Firebase service-account JSON in
#   FCM_SERVICE_ACCOUNT_JSON  (the JSON contents)  and the project id is read from it.
# Without it, push is skipped silently; in-app notifications (live via ActionCable) still work.
class PushNotifier
  SCOPE = "https://www.googleapis.com/auth/firebase.messaging".freeze

  def self.configured? = ENV["FCM_SERVICE_ACCOUNT_JSON"].present?

  def self.deliver(notification)
    return unless configured?
    tokens = notification.user.device_tokens.pluck(:token)
    return if tokens.empty?
    creds = JSON.parse(ENV["FCM_SERVICE_ACCOUNT_JSON"])
    access = authorizer(creds).fetch_access_token!["access_token"]
    uri = URI("https://fcm.googleapis.com/v1/projects/#{creds['project_id']}/messages:send")
    tokens.each do |t|
      req = Net::HTTP::Post.new(uri, "Content-Type" => "application/json", "Authorization" => "Bearer #{access}")
      req.body = { message: { token: t, notification: { title: notification.title, body: notification.body.to_s },
                              webpush: { fcm_options: { link: notification.url.presence || "/" } } } }.to_json
      res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) { |h| h.request(req) }
      DeviceToken.where(token: t).delete_all if res.code == "404" # token no longer valid
    end
  rescue StandardError => e
    Rails.logger.warn("[push] #{e.class}: #{e.message}")
  end

  def self.authorizer(creds)
    Google::Auth::ServiceAccountCredentials.make_creds(json_key_io: StringIO.new(creds.to_json), scope: SCOPE)
  end
end
