class Admin::CategoriesController < Admin::ResourceController
  self.resource_class = Category
  self.title = "Parenting categories"
  self.order_by = { group_key: :asc, position: :asc }
  self.permitted = %i[name_en name_hi slug group_key icon position]
  self.columns = [
    [ "", ->(r) { r.icon } ], [ "Name", ->(r) { r.name_en } ], [ "Hindi", ->(r) { r.name_hi } ],
    [ "Section", ->(r) { Category::GROUPS[r.group_key]&.first } ], [ "Articles", ->(r) { r.articles.count } ]
  ]
  self.fields = [
    { name: :name_en, label: "Name (English)" }, { name: :name_hi, label: "Name (Hindi)" },
    { name: :slug, label: "URL slug (lowercase-with-dashes)" },
    { name: :group_key, label: "Section", as: :select, options: Category::GROUPS.map { |k, v| [ v.first, k ] } },
    { name: :icon, label: "Emoji icon" }, { name: :position, label: "Order", as: :number }
  ]
  def defaults = { group_key: "baby_care", icon: "🍼" }
end
