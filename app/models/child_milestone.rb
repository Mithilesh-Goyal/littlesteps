class ChildMilestone < ApplicationRecord
  belongs_to :child
  belongs_to :milestone
  validates :achieved_on, presence: true
  validates :milestone_id, uniqueness: { scope: :child_id }
end
