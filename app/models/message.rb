class Message < ApplicationRecord
  belongs_to :consultation
  belongs_to :sender, class_name: "User"
  has_one_attached :file

  KINDS = %w[text image document voice system].freeze
  IMAGE_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze
  DOC_TYPES = %w[application/pdf application/msword application/vnd.openxmlformats-officedocument.wordprocessingml.document text/plain].freeze
  VOICE_TYPES = %w[audio/webm audio/ogg audio/mp4 audio/mpeg audio/wav audio/x-wav audio/aac].freeze
  # Browsers' recorders emit webm/mp4 audio that content sniffing may label as video/*.
  VOICE_BLOB_TYPES = (VOICE_TYPES + %w[video/webm video/mp4 video/ogg]).freeze
  MAX_BYTES = { "image" => 8.megabytes, "document" => 15.megabytes, "voice" => 10.megabytes }.freeze

  validates :kind, inclusion: { in: KINDS }
  validates :body, length: { maximum: 4000 }
  validate :content_present
  validate :chat_is_open, on: :create
  validate :file_is_allowed

  scope :chronological, -> { order(:created_at, :id) }
  scope :search, ->(q) { where("body ILIKE ?", "%#{sanitize_sql_like(q.to_s.strip)}%") }

  after_create_commit :broadcast_new
  after_create_commit :touch_consultation
  after_create_commit :notify_recipient

  # Classify an uploaded blob into a message kind; nil when the type is not allowed.
  def self.kind_for_content_type(ct)
    ct = ct.to_s.split(";").first
    return "image" if IMAGE_TYPES.include?(ct)
    return "voice" if VOICE_TYPES.include?(ct)
    return "document" if DOC_TYPES.include?(ct)
    nil
  end

  def system? = kind == "system"
  def from_parent? = sender_id == consultation.user_id
  def role = system? ? "system" : (from_parent? ? "parent" : "admin")
  def read? = read_at.present?

  def broadcast_receipt
    broadcast_replace_to consultation, target: "receipt_#{id}", partial: "messages/receipt", locals: { message: self }
  end

  private

  def content_present
    errors.add(:base, "Write a message or attach a file") if kind != "system" && body.blank? && !file.attached?
  end

  def chat_is_open
    errors.add(:base, "This consultation is no longer open for new messages") if !system? && !consultation.open?
    errors.add(:base, "You can't post in this consultation") if !system? && sender_id != consultation.user_id && !sender.admin?
  end

  def file_is_allowed
    return unless file.attached?
    allowed = { "image" => IMAGE_TYPES, "document" => DOC_TYPES, "voice" => VOICE_BLOB_TYPES }[kind]
    ct = file.blob.content_type.to_s.split(";").first
    if allowed.nil? || !allowed.include?(ct)
      errors.add(:file, "type is not allowed")
    elsif file.blob.byte_size > MAX_BYTES[kind]
      errors.add(:file, "is too large (max #{MAX_BYTES[kind] / 1.megabyte} MB)")
    end
  end

  def broadcast_new
    broadcast_append_to consultation, target: "messages", partial: "messages/message", locals: { message: self }
  end

  def touch_consultation
    consultation.update_column(:last_message_at, created_at) unless system?
  end

  def notify_recipient
    return if system?
    snippet = body.presence || { "image" => "📷 Photo", "document" => "📄 Document", "voice" => "🎤 Voice message" }[kind]
    if from_parent?
      User.admins.find_each do |a|
        Notification.deliver(a, title: "#{consultation.user.name}: new message", body: snippet.truncate(90), kind: "chat", url: "/admin/chats/#{consultation_id}", push: false)
      end
    else
      Notification.deliver(consultation.user, title: "Expert replied", body: snippet.truncate(90), kind: "chat", url: "/chat/#{consultation_id}")
    end
  end
end
