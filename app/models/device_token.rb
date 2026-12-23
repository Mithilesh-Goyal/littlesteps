class DeviceToken < ApplicationRecord
  belongs_to :user
  validates :token, presence: true, uniqueness: true, length: { maximum: 4096 }
end
