# Content that applies to a range of child ages, expressed in months.
module AgeRanged
  extend ActiveSupport::Concern

  included do
    scope :for_month, ->(m) { where("min_month <= ? AND max_month >= ?", m, m) }
    validates :min_month, :max_month, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
    validate :range_is_ordered
  end

  def age_range_label
    AgeGroup.range_label(min_month, max_month)
  end

  private

  def range_is_ordered
    errors.add(:max_month, "must be at least the minimum age") if min_month && max_month && max_month < min_month
  end
end
