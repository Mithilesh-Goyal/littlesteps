class Consultation < ApplicationRecord
  belongs_to :user
  belongs_to :child, optional: true
  belongs_to :package
  belongs_to :payment
  has_many :messages, dependent: :destroy
  has_many :reviews, dependent: :nullify
  has_many :appointments, dependent: :nullify

  STATUSES = %w[active closed expired].freeze
  validates :status, inclusion: { in: STATUSES }
  validate { errors.add(:user, "must be a parent account") if user && !user.parent? }

  scope :newest, -> { order(Arel.sql("COALESCE(last_message_at, created_at) DESC")) }
  scope :open_now, -> { where(status: "active").where("expires_at > ?", Time.current) }
  scope :completed, -> { where(status: %w[closed expired]) }

  def open? = status == "active" && expires_at > Time.current
  def effective_status = status == "active" && expires_at <= Time.current ? "expired" : status
  def days_left = open? ? ((expires_at - Time.current) / 1.day).ceil : 0

  def last_human_message = messages.where.not(kind: "system").order(:created_at).last

  # Waiting for the expert when the last human message came from the parent.
  def pending_reply?
    open? && last_human_message&.sender_id == user_id
  end

  def unread_count_for(viewer) = messages.where.not(sender_id: viewer.id).where(read_at: nil, kind: %w[text image document voice]).count

  def mark_read_for!(viewer)
    ids = messages.where.not(sender_id: viewer.id).where(read_at: nil).pluck(:id)
    return if ids.empty?
    now = Time.current
    messages.where(id: ids).update_all(read_at: now)
    Message.where(id: ids).find_each { |m| m.broadcast_receipt }
  end

  def close!(by:, reason: nil)
    return unless status == "active"
    update!(status: "closed", closed_at: Time.current)
    text = reason == "refunded" ? "This consultation was closed after a refund." : "This consultation was closed#{by ? ' by ' + by.name : ''}."
    Message.create!(consultation: self, sender: by || user, kind: "system", body: text)
    return if by.nil?
    other = by.admin? ? user : nil
    Notification.deliver(other, title: "Consultation closed", body: "Your consultation was marked complete. Please rate your experience.", kind: "consultation", url: "/chat/#{id}") if other
  end

  # Called by the daily job.
  def self.expire_and_remind!
    where(status: "active").where("expires_at <= ?", Time.current).find_each do |c|
      c.update!(status: "expired")
      Notification.deliver(c.user, title: "Consultation expired", body: "Your #{c.package.name} has ended. You can renew anytime.", kind: "expiry", url: "/packages")
    end
    open_now.where(expiry_reminded_at: nil).where("expires_at <= ?", 2.days.from_now).find_each do |c|
      c.update!(expiry_reminded_at: Time.current)
      Notification.deliver(c.user, title: "Consultation ending soon", body: "Your consultation expires on #{c.expires_at.strftime('%d %b')}.", kind: "expiry", url: "/chat/#{c.id}")
    end
  end
end
