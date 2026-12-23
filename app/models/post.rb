class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  STATUSES = %w[pending approved hidden].freeze
  validates :title, presence: true, length: { maximum: 140 }
  validates :body, presence: true, length: { maximum: 3000 }
  validates :status, inclusion: { in: STATUSES }
  scope :approved, -> { where(status: "approved").order(created_at: :desc) }
end
