class Appointment < ApplicationRecord
  belongs_to :user
  belongs_to :child, optional: true
  belongs_to :consultation, optional: true
  STATUSES = %w[requested confirmed completed cancelled].freeze
  MODES = %w[chat video].freeze # video is future-ready: stored, not yet connected to a provider
  validates :scheduled_at, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :mode, inclusion: { in: MODES }
  validate :in_the_future, on: :create
  scope :upcoming, -> { where("scheduled_at >= ?", Time.current).where.not(status: "cancelled").order(:scheduled_at) }

  private

  def in_the_future
    errors.add(:scheduled_at, "must be in the future") if scheduled_at && scheduled_at < Time.current
  end
end
