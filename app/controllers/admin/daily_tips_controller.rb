class Admin::DailyTipsController < Admin::ResourceController
  self.resource_class = DailyTip
  self.title = "Daily tips"
  self.intro = "Tips rotate daily and are matched to the child's age. The same tip is shown all day."
  self.search_columns = %w[text_en]
  self.filter_param = :kind
  self.filter_values = DailyTip::KINDS
  self.permitted = %i[kind min_month max_month text_en text_hi active]
  self.columns = [ [ "Type", ->(r) { r.kind } ], [ "Tip", ->(r) { r.text_en.truncate(90) } ], [ "Ages", ->(r) { r.age_range_label } ], [ "Active", ->(r) { r.active? ? "Yes" : "No" } ] ]
  self.fields = [
    { name: :kind, label: "Type", as: :select, options: DailyTip::KINDS }, { name: :text_en, label: "Text (English)", as: :text, rows: 3 },
    { name: :text_hi, label: "Text (Hindi)", as: :text, rows: 3 },
    { name: :min_month, label: "From (months)", as: :number }, { name: :max_month, label: "Until (months)", as: :number },
    { name: :active, label: "Active", as: :check }
  ]
  def defaults = { active: true, min_month: 0, max_month: 144, kind: "tip" }
end
