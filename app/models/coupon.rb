class Coupon < ApplicationRecord
  belongs_to :owner, class_name: "User", optional: true
  has_many :payments, dependent: :nullify
  before_validation { self.code = code.to_s.strip.upcase }
  validates :code, presence: true, uniqueness: true, format: { with: /\A[A-Z0-9_-]{3,24}\z/ }
  validates :percent_off, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 100 }
  validates :max_uses, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  def usable_by?(user)
    return false unless active?
    return false if expires_at && expires_at < Time.current
    return false if max_uses && uses_count >= max_uses
    return false if owner_id && owner_id != user.id
    true
  end

  def discount_for(amount_paise) = (amount_paise * percent_off / 100.0).round
end
