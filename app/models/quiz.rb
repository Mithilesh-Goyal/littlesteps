class Quiz < ApplicationRecord
  include Localizable
  include AgeRanged
  has_many :quiz_attempts, dependent: :destroy
  localizes :title
  validates :title_en, presence: true
  scope :published, -> { where(published: true) }
  # questions: [{ "q": "...", "options": ["a","b"], "answer": 0, "explain": "..." }]
end
