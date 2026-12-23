class Vaccination < ApplicationRecord
  belongs_to :child
  validates :name, :due_on, presence: true
  scope :pending, -> { where(given_on: nil) }
  scope :due_within, ->(days) { pending.where(due_on: Date.current..(Date.current + days)) }

  def overdue? = given_on.nil? && due_on < Date.current
  def status = given_on ? :given : (overdue? ? :overdue : :upcoming)
end
