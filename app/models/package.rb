class Package < ApplicationRecord
  has_many :payments, dependent: :restrict_with_error
  has_many :consultations, dependent: :restrict_with_error
  validates :name, presence: true
  validates :price_paise, numericality: { only_integer: true, greater_than_or_equal_to: 100 }
  validates :validity_days, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 365 }
  scope :active, -> { where(active: true).order(:position, :price_paise) }

  def price_rupees = price_paise / 100.0
  def price_rupees=(v)
    self.price_paise = (BigDecimal(v.to_s) * 100).to_i if v.to_s.match?(/\A\d+(\.\d{1,2})?\z/)
  end
  def feature_list = features.to_s.lines.map(&:strip).reject(&:blank?)
end
