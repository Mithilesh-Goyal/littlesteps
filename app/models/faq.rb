class Faq < ApplicationRecord
  include Localizable
  localizes :question, :answer
  validates :question_en, :answer_en, presence: true
  scope :published, -> { where(published: true).order(:position, :id) }
end
