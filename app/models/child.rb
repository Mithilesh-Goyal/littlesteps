class Child < ApplicationRecord
  belongs_to :user
  has_one_attached :photo
  has_many :growth_records, -> { order(:measured_on) }, dependent: :destroy
  has_many :vaccinations, -> { order(:due_on) }, dependent: :destroy
  has_many :child_logs, dependent: :destroy
  has_many :child_milestones, dependent: :destroy
  has_many :consultations, dependent: :nullify
  has_many :appointments, dependent: :nullify

  encrypts :medical_history

  GENDERS = %w[girl boy other].freeze

  validates :name, presence: true, length: { maximum: 60 }
  validates :gender, inclusion: { in: GENDERS }
  validates :date_of_birth, presence: true
  validate :dob_is_reasonable
  validate :owner_is_parent
  validates :birth_weight_kg, numericality: { greater_than: 0.3, less_than: 8 }, allow_nil: true
  validates :birth_height_cm, numericality: { greater_than: 20, less_than: 70 }, allow_nil: true

  after_create :build_vaccination_schedule

  def age_months(on = Date.current)
    m = (on.year - date_of_birth.year) * 12 + (on.month - date_of_birth.month)
    m -= 1 if on.day < date_of_birth.day
    [ m, 0 ].max
  end

  def age_label
    m = age_months
    if m < 1 then "#{(Date.current - date_of_birth).to_i} days"
    elsif m < 24 then "#{m} month#{'s' unless m == 1}"
    else
      y, mo = m.divmod(12)
      mo.zero? ? "#{y} years" : "#{y} yrs #{mo} mo"
    end
  end

  def age_group = AgeGroup.for_month(age_months)

  def latest_growth = growth_records.last

  def pronoun_possessive = { "girl" => "her", "boy" => "his" }.fetch(gender, "their")

  def avatar_emoji
    case gender when "girl" then "👧" when "boy" then "👦" else "🧒" end.then { |e| age_months < 12 ? "👶" : e }
  end

  def next_vaccination = vaccinations.where(given_on: nil).order(:due_on).first

  private

  def owner_is_parent
    errors.add(:base, "Child profiles can only belong to parent accounts") if user && !user.parent?
  end

  def dob_is_reasonable
    return unless date_of_birth
    errors.add(:date_of_birth, "cannot be in the future") if date_of_birth > Date.current
    errors.add(:date_of_birth, "must be within the last 18 years") if date_of_birth < 18.years.ago.to_date
  end

  def build_vaccination_schedule
    VaccinationSchedule.build_for(self)
  end
end
