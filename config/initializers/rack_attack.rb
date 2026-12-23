class Rack::Attack
  throttle("logins/ip", limit: 10, period: 1.minute) { |r| r.ip if r.post? && r.path.in?(%w[/login /users/sign_in]) }
  throttle("logins/identity", limit: 6, period: 1.minute) do |r|
    r.params.dig("user", "login").to_s.downcase.presence if r.post? && r.path.in?(%w[/login /users/sign_in])
  end
  throttle("signups/ip", limit: 8, period: 1.hour) { |r| r.ip if r.post? && r.path == "/signup" }
  throttle("password-reset/ip", limit: 5, period: 1.hour) { |r| r.ip if r.post? && r.path == "/users/password" }
  throttle("uploads/user", limit: 40, period: 1.minute) { |r| r.session["warden.user.user.key"]&.first&.first if r.post? && r.path.match?(%r{/messages\z}) }
  self.throttled_responder = ->(_req) { [ 429, { "Content-Type" => "text/plain" }, [ "Too many attempts. Please wait a minute and try again.\n" ] ] }
end
Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new if Rails.env.development?
Rack::Attack.enabled = !Rails.env.test?
