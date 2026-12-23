class ExploreController < ApplicationController
  before_action :require_parent!

  def index
    @groups = Category::GROUPS
    @categories = Category.ordered.group_by(&:group_key)
    @counts = Article.published.group(:category_id).count
  end

  def show
    @category = Category.find_by!(slug: params[:slug])
    scope = @category.articles.published
    scope = scope.where(kind: params[:kind]) if Article::KINDS.include?(params[:kind])
    @articles = scope.for_month(current_child&.age_months || 0).newest.to_a if params[:for_age] == "1"
    @articles ||= scope.newest.to_a
    @all_count = @category.articles.published.count
  end
end
