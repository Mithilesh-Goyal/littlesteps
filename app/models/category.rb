class Category < ApplicationRecord
  include Localizable
  GROUPS = {
    "baby_care" => [ "Baby Care (0–12 months)", "शिशु देखभाल (0–12 माह)" ],
    "food" => [ "Food & Nutrition", "भोजन और पोषण" ],
    "health" => [ "Child Health & Common Problems", "बाल स्वास्थ्य" ],
    "behaviour" => [ "Behaviour & Psychology", "व्यवहार और मनोविज्ञान" ],
    "growth" => [ "Growth & Development", "विकास" ],
    "parenting" => [ "Parenting & Education", "पालन-पोषण और शिक्षा" ],
    "special" => [ "Special Parenting Guidance", "विशेष मार्गदर्शन" ]
  }.freeze

  has_many :articles, dependent: :nullify
  localizes :name
  validates :name_en, :slug, presence: true
  validates :slug, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }
  validates :group_key, inclusion: { in: GROUPS.keys }
  scope :ordered, -> { order(:position, :id) }

  def group_name = GROUPS[group_key][I18n.locale == :hi ? 1 : 0]
  def to_param = slug
end
