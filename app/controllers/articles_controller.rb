class ArticlesController < ApplicationController
  before_action :require_parent!
  def show
    @article = Article.published.find_by!(slug: params[:slug])
    Article.where(id: @article.id).update_all("views_count = views_count + 1")
    @bookmarked = current_user.bookmarks.exists?(article_id: @article.id)
    @related = Article.published.where(category_id: @article.category_id).where.not(id: @article.id).newest.limit(3)
  end
end
