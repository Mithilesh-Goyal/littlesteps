class ChildLog < ApplicationRecord
  KINDS = %w[food sleep activity doctor].freeze
  belongs_to :child
  validates :kind, inclusion: { in: KINDS }
  validates :title, presence: true, length: { maximum: 120 }
  validates :logged_at, presence: true
  validates :minutes, numericality: { only_integer: true, greater_than: 0, less_than: 1440 }, allow_nil: true
  scope :of_kind, ->(k) { where(kind: k) }
  scope :recent, -> { order(logged_at: :desc) }

  def future? = logged_at > Time.current
end
