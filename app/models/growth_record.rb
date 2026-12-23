class GrowthRecord < ApplicationRecord
  belongs_to :child
  validates :measured_on, presence: true
  validates :weight_kg, numericality: { greater_than: 0.3, less_than: 150 }, allow_nil: true
  validates :height_cm, numericality: { greater_than: 20, less_than: 220 }, allow_nil: true
  validates :head_cm, numericality: { greater_than: 20, less_than: 70 }, allow_nil: true
  validate :has_a_measurement
  validate :not_before_birth

  private

  def has_a_measurement
    errors.add(:base, "Enter at least weight or height") if weight_kg.nil? && height_cm.nil? && head_cm.nil?
  end

  def not_before_birth
    return unless measured_on && child
    errors.add(:measured_on, "cannot be before birth or in the future") if measured_on < child.date_of_birth || measured_on > Date.current
  end
end
