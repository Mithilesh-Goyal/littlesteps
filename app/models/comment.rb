class Comment < ApplicationRecord
  belongs_to :post
  belongs_to :user
  validates :body, presence: true, length: { maximum: 1500 }
  scope :visible, -> { where(status: "approved").order(:created_at) }
end
