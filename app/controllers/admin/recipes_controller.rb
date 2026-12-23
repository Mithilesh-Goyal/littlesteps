class Admin::RecipesController < Admin::ResourceController
  self.resource_class = Recipe
  self.title = "Recipes & food planner"
  self.search_columns = %w[title_en ingredients]
  self.filter_param = :meal
  self.filter_values = Recipe::MEALS
  self.permitted = %i[title_en title_hi meal min_month max_month prep_minutes ingredients steps nutrient_focus emoji published photo]
  self.columns = [
    [ "", ->(r) { r.emoji } ], [ "Recipe", ->(r) { r.title_en } ], [ "Meal", ->(r) { r.meal } ], [ "Ages", ->(r) { r.age_range_label } ],
    [ "Focus", ->(r) { r.nutrient_focus } ], [ "Status", ->(r) { r.published? ? "Published" : "Draft" } ]
  ]
  self.fields = [
    { name: :title_en, label: "Title (English)" }, { name: :title_hi, label: "Title (Hindi)" },
    { name: :meal, label: "Meal", as: :select, options: Recipe::MEALS }, { name: :emoji, label: "Emoji" },
    { name: :min_month, label: "From (months)", as: :number }, { name: :max_month, label: "Until (months)", as: :number },
    { name: :prep_minutes, label: "Prep time (min)", as: :number },
    { name: :nutrient_focus, label: "Nutrient focus", as: :select, options: %w[iron calcium protein vitamins energy fibre], blank: true },
    { name: :ingredients, label: "Ingredients (one per line)", as: :text, rows: 6 },
    { name: :steps, label: "Preparation steps (one per line)", as: :text, rows: 8 },
    { name: :photo, label: "Photo", as: :file }, { name: :published, label: "Published", as: :check }
  ]
  def defaults = { published: true, min_month: 6, max_month: 60, meal: "lunch" }
end
