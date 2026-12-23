class RecipesController < ApplicationController
  before_action :require_parent!
  def index
    scope = Recipe.published
    scope = scope.where(meal: params[:meal]) if Recipe::MEALS.include?(params[:meal])
    scope = scope.where(nutrient_focus: params[:nutrient]) if params[:nutrient].present?
    scope = scope.for_month(current_child.age_months) if params[:for_age] == "1" && current_child
    @recipes = scope.order(:min_month, :id)
  end

  def show = @recipe = Recipe.published.find(params[:id])
end
