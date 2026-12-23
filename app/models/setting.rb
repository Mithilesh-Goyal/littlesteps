class Setting < ApplicationRecord
  DEFAULTS = {
    "expert_name" => "Dr. Sarika Goyal",
    "expert_title" => "Parenting & child care expert",
    "support_email" => "support@littlesteps.example",
    "business_name" => "LittleSteps Parenting",
    "business_address" => "Add your registered business address in Admin → Settings",
    "gstin" => "",
    "emergency_numbers" => "108 (ambulance)  •  112 (emergency)  •  1098 (Childline)",
    "disclaimer" => "LittleSteps provides general parenting education. It does not replace a qualified doctor, is not a diagnosis, and never gives medicine doses. In an emergency, go to the nearest hospital or call 108/112."
  }.freeze

  validates :key, presence: true, uniqueness: true

  def self.get(key) = find_by(key: key)&.value.presence || DEFAULTS[key]
  def self.set(key, value) = find_or_initialize_by(key: key).tap { |s| s.update!(value: value) }
end
