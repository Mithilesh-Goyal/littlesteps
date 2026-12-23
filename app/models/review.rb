class Review < ApplicationRecord
  belongs_to :user
  belongs_to :consultation, optional: true
  validates :rating, inclusion: { in: 1..5 }
  validates :comment, length: { maximum: 1000 }
  scope :approved, -> { where(approved: true) }
end
