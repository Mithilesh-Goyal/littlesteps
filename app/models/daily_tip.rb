class DailyTip < ApplicationRecord
  include Localizable
  include AgeRanged
  KINDS = %w[tip food care activity expert].freeze
  localizes :text
  validates :text_en, presence: true
  validates :kind, inclusion: { in: KINDS }
  scope :active, -> { where(active: true) }

  # Same tip all day for a given child age; rotates daily.
  def self.for_today(kind, month, date = Date.current)
    pool = active.where(kind: kind).for_month(month).order(:id).to_a
    pool.empty? ? nil : pool[(date.yday + date.year) % pool.size]
  end
end
