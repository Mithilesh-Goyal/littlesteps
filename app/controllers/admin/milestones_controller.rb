class Admin::MilestonesController < Admin::ResourceController
  self.resource_class = Milestone
  self.title = "Development milestones"
  self.order_by = { age_months: :asc, area: :asc }
  self.filter_param = :area
  self.filter_values = Milestone::AREAS
  self.permitted = %i[area age_months title_en title_hi]
  self.columns = [ [ "Age (months)", ->(r) { r.age_months } ], [ "Area", ->(r) { r.area } ], [ "Milestone", ->(r) { r.title_en } ] ]
  self.fields = [
    { name: :area, label: "Area", as: :select, options: Milestone::AREAS }, { name: :age_months, label: "Typical age (months)", as: :number },
    { name: :title_en, label: "Title (English)" }, { name: :title_hi, label: "Title (Hindi)" }
  ]
  def defaults = { area: "motor" }
end
