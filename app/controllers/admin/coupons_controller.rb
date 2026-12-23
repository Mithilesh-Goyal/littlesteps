class Admin::CouponsController < Admin::ResourceController
  self.resource_class = Coupon
  self.title = "Coupons"
  self.intro = "Referral coupons created automatically for referring parents also appear here."
  self.search_columns = %w[code]
  self.permitted = %i[code percent_off max_uses expires_at active]
  self.columns = [
    [ "Code", ->(r) { r.code } ], [ "Discount", ->(r) { "#{r.percent_off}%" } ],
    [ "Used", ->(r) { "#{r.uses_count}#{r.max_uses ? " / #{r.max_uses}" : ''}" } ],
    [ "Owner", ->(r) { r.owner&.name || "Anyone" } ], [ "Status", ->(r) { r.active? ? "Active" : "Off" } ]
  ]
  self.fields = [
    { name: :code, label: "Code (letters/numbers)" },
    { name: :percent_off, label: "Percent off (100 = free)", as: :number },
    { name: :max_uses, label: "Max uses (blank = unlimited)", as: :number },
    { name: :expires_at, label: "Expires at", as: :datetime },
    { name: :active, label: "Active", as: :check }
  ]
  def defaults = { active: true, percent_off: 10 }
end
