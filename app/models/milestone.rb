class Milestone < ApplicationRecord
  include Localizable
  AREAS = %w[motor speech cognitive social].freeze
  has_many :child_milestones, dependent: :destroy
  localizes :title
  validates :area, inclusion: { in: AREAS }
  validates :title_en, presence: true
  validates :age_months, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
