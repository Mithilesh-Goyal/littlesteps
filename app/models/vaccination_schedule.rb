# A typical India immunisation schedule (UIP / IAP style). Shown as a reminder aid only;
# the child's own doctor's schedule always takes precedence.
module VaccinationSchedule
  DISCLAIMER = "This is a general reminder list based on the commonly followed India schedule. Always confirm exact vaccines and dates with your paediatrician."

  # [name, offset in weeks from birth]
  ITEMS = [
    [ "BCG", 0 ], [ "OPV 0", 0 ], [ "Hepatitis B (birth dose)", 0 ],
    [ "DPT/Pentavalent 1", 6 ], [ "OPV 1", 6 ], [ "Rotavirus 1", 6 ], [ "PCV 1", 6 ], [ "IPV 1", 6 ],
    [ "DPT/Pentavalent 2", 10 ], [ "OPV 2", 10 ], [ "Rotavirus 2", 10 ],
    [ "DPT/Pentavalent 3", 14 ], [ "OPV 3", 14 ], [ "Rotavirus 3", 14 ], [ "PCV 2", 14 ], [ "IPV 2", 14 ],
    [ "Measles–Rubella (MR) 1", 39 ], [ "PCV booster", 39 ],
    [ "MR 2", 69 ], [ "DPT booster 1", 69 ], [ "OPV booster", 69 ],
    [ "DPT booster 2", 260 ]
  ].freeze

  def self.build_for(child)
    rows = ITEMS.map do |name, weeks|
      due = child.date_of_birth + weeks.weeks
      { child_id: child.id, name: name, due_on: due, created_at: Time.current, updated_at: Time.current }
    end
    Vaccination.insert_all(rows)
  end
end
