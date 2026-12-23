class Notification < ApplicationRecord
  belongs_to :user
  KINDS = %w[general chat payment consultation expiry vaccination tip article milestone referral deletion followup].freeze
  validates :title, presence: true
  scope :unread, -> { where(read_at: nil) }
  scope :newest, -> { order(created_at: :desc) }
  after_create_commit :broadcast_live

  def self.deliver(user, title:, body: nil, kind: "general", url: nil, push: true)
    return unless user
    n = create!(user: user, title: title, body: body, kind: kind, url: url)
    PushJob.perform_later(n.id) if push
    n
  end

  def unread? = read_at.nil?

  private

  def broadcast_live
    broadcast_replace_to [ user, :notifications ], target: "notif_badge", partial: "notifications/badge", locals: { user: user }
    broadcast_prepend_to [ user, :notifications ], target: "toasts", partial: "notifications/toast", locals: { notification: self }
  end
end
