class PushJob < ApplicationJob
  queue_as :default
  def perform(notification_id)
    n = Notification.find_by(id: notification_id)
    PushNotifier.deliver(n) if n
  end
end
