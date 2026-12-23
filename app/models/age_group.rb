module AgeGroup
  GROUPS = [
    { key: "newborn", from: 0,  to: 5,   en: "Newborn (0–6 months)",   hi: "नवजात (0–6 माह)" },
    { key: "infant",  from: 6,  to: 11,  en: "Infant (6–12 months)",   hi: "शिशु (6–12 माह)" },
    { key: "toddler", from: 12, to: 23,  en: "Toddler (1–2 years)",    hi: "टॉडलर (1–2 वर्ष)" },
    { key: "preschool", from: 24, to: 59, en: "Preschooler (2–5 years)", hi: "प्रीस्कूलर (2–5 वर्ष)" },
    { key: "school",  from: 60, to: 144, en: "School age (5+ years)",  hi: "स्कूल आयु (5+ वर्ष)" }
  ].freeze

  def self.for_month(m)
    GROUPS.find { |g| m >= g[:from] && m <= g[:to] } || GROUPS.last
  end

  def self.label(group)
    I18n.locale == :hi ? group[:hi] : group[:en]
  end

  def self.range_label(min, max)
    return "All ages" if min <= 0 && max >= 144
    fmt = ->(m) { m < 24 ? "#{m}m" : "#{(m / 12.0).round(1).to_s.sub(/\.0\z/, '')}y" }
    "#{fmt.call(min)} – #{fmt.call(max + 1)}"
  end
end
