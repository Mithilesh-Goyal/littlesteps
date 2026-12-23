class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  devise :omniauthable, omniauth_providers: [ :google_oauth2 ] if ENV["GOOGLE_CLIENT_ID"].present?

  has_one_attached :avatar
  has_many :children, dependent: :destroy
  has_many :consultations, dependent: :destroy
  has_many :payments, dependent: :nullify
  has_many :notifications, dependent: :destroy
  has_many :device_tokens, dependent: :destroy
  has_many :bookmarks, dependent: :destroy
  has_many :bookmarked_articles, through: :bookmarks, source: :article
  has_many :reviews, dependent: :destroy
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy
  has_many :messages, foreign_key: :sender_id, dependent: :destroy
  belongs_to :referred_by, class_name: "User", optional: true

  attr_accessor :login, :consent

  before_validation :normalize_phone
  before_validation :normalize_email
  before_create :assign_referral_code
  after_create :reward_referral

  validates :name, presence: true, length: { maximum: 80 }
  validates :phone, format: { with: /\A\+91[6-9]\d{9}\z/, message: "must be a valid 10-digit Indian mobile number" }, allow_nil: true
  validates :phone, uniqueness: true, allow_nil: true
  validates :role, inclusion: { in: %w[parent admin] }
  validates :locale, inclusion: { in: %w[en hi] }
  validate :email_or_phone_present
  validate :consent_given, on: :create

  scope :parents, -> { where(role: "parent") }
  scope :admins, -> { where(role: "admin") }
  scope :active_recently, -> { where("last_seen_at > ?", 30.days.ago) }

  def admin? = role == "admin"
  def parent? = role == "parent"

  def email_required? = false

  def active_for_authentication?
    super && active? && anonymized_at.nil?
  end

  def inactive_message
    active? ? super : :blocked
  end

  def online?
    last_seen_at.present? && last_seen_at > 2.minutes.ago
  end

  def display_contact = email.presence || phone

  # Sign in with email or mobile number.
  def self.find_for_database_authentication(conditions)
    login = conditions[:login].to_s.strip
    return nil if login.blank?
    if login.include?("@")
      find_by(email: login.downcase)
    else
      find_by(phone: normalize_phone_number(login))
    end
  end

  def self.normalize_phone_number(raw)
    digits = raw.to_s.gsub(/\D/, "")
    digits = digits.delete_prefix("91") if digits.length == 12 && digits.start_with?("91")
    digits = digits.delete_prefix("0") if digits.length == 11 && digits.start_with?("0")
    digits.length == 10 ? "+91#{digits}" : raw.presence
  end

  def self.from_omniauth(auth)
    user = find_by(provider: auth.provider, uid: auth.uid) || find_by(email: auth.info.email.to_s.downcase)
    return user.tap { |u| u.update(provider: auth.provider, uid: auth.uid) if u && u.uid.blank? } if user
    create(provider: auth.provider, uid: auth.uid, email: auth.info.email, name: auth.info.name.presence || auth.info.email,
           password: Devise.friendly_token[0, 24], consent_at: Time.current)
  end

  def request_deletion!
    update!(deletion_requested_at: Time.current)
    User.admins.find_each do |a|
      Notification.deliver(a, title: "Data deletion requested", body: "#{name} asked for their data to be deleted.", kind: "deletion", url: "/admin/users/#{id}")
    end
  end

  # Erases personal and child data; keeps payment rows (legal/accounting retention) detached from identity.
  def anonymize!
    transaction do
      payments.update_all(child_id: nil, buyer_name: "Deleted user", buyer_email: nil, buyer_phone: nil)
      Consultation.where(user_id: id).update_all(child_id: nil)
      children.destroy_all
      consultations.each { |c| c.messages.destroy_all }
      notifications.destroy_all
      device_tokens.destroy_all
      bookmarks.destroy_all
      posts.destroy_all
      comments.destroy_all
      appointments.destroy_all
      avatar.purge if avatar.attached?
      update_columns(name: "Deleted user", email: nil, phone: nil, provider: nil, uid: nil, active: false,
                     anonymized_at: Time.current, encrypted_password: Devise.friendly_token)
    end
  end

  private

  def consent_given
    return if provider.present? || admin?
    errors.add(:consent, "is required to create an account") unless [ "1", "true", true ].include?(consent)
  end

  def normalize_phone
    self.phone = phone.present? ? self.class.normalize_phone_number(phone) : nil
  end

  def normalize_email
    self.email = email.present? ? email.strip.downcase : nil
  end

  def email_or_phone_present
    errors.add(:base, "Enter an email address or mobile number") if email.blank? && phone.blank?
  end

  def assign_referral_code
    self.consent_at ||= Time.current
    loop do
      self.referral_code = "LS#{SecureRandom.alphanumeric(6).upcase}"
      break unless User.exists?(referral_code: referral_code)
    end
  end

  def reward_referral
    return unless referred_by
    [ self, referred_by ].each do |u|
      c = Coupon.create!(code: "REF#{SecureRandom.alphanumeric(7).upcase}", percent_off: 10, max_uses: 1, owner: u, expires_at: 90.days.from_now)
      Notification.deliver(u, title: "You earned a referral coupon", body: "Use code #{c.code} for 10% off your next consultation.", kind: "referral", url: "/packages")
    end
  end
end
