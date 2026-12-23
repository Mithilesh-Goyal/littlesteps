class Recipe < ApplicationRecord
  include Localizable
  include AgeRanged
  MEALS = %w[puree breakfast lunch dinner snack].freeze
  has_one_attached :photo
  localizes :title
  validates :title_en, :ingredients, :steps, presence: true
  validates :meal, inclusion: { in: MEALS }
  scope :published, -> { where(published: true) }
  def ingredient_list = ingredients.to_s.lines.map(&:strip).reject(&:blank?)
  def step_list = steps.to_s.lines.map(&:strip).reject(&:blank?)
end
