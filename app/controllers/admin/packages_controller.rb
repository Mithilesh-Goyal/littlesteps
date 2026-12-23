class Admin::PackagesController < Admin::ResourceController
  self.resource_class = Package
  self.title = "Consultation packages"
  self.intro = "Prices are in rupees and apply to new purchases immediately. Existing consultations are not affected."
  self.order_by = { position: :asc, price_paise: :asc }
  self.permitted = %i[name description price_rupees validity_days features active highlighted position]
  self.columns = [
    [ "Name", ->(r) { r.name } ], [ "Price", ->(r) { "₹#{r.price_rupees.to_i}" } ], [ "Validity", ->(r) { "#{r.validity_days} days" } ],
    [ "Status", ->(r) { r.active? ? "Active" : "Hidden" } ]
  ]
  self.fields = [
    { name: :name, label: "Package name" },
    { name: :description, label: "Short description", as: :text, rows: 2 },
    { name: :price_rupees, label: "Price (₹)", as: :number, hint: "Minimum ₹1. Razorpay charges in paise internally." },
    { name: :validity_days, label: "Validity (days)", as: :number },
    { name: :features, label: "Features (one per line)", as: :text, rows: 5 },
    { name: :position, label: "Display order", as: :number },
    { name: :highlighted, label: "Highlight as most popular", as: :check },
    { name: :active, label: "Available for purchase", as: :check }
  ]
  def defaults = { active: true, validity_days: 7, price_paise: 19900 }
end
