class BookmarksController < ApplicationController
  before_action :require_parent!
  before_action :set_article, only: [ :create, :destroy ]

  def index
    @articles = current_user.bookmarked_articles.published.order("bookmarks.created_at DESC")
  end

  def create
    current_user.bookmarks.find_or_create_by!(article: @article)
    redirect_back fallback_location: article_path(@article), notice: "Saved to your bookmarks."
  end

  def destroy
    current_user.bookmarks.where(article: @article).destroy_all
    redirect_back fallback_location: bookmarks_path, notice: "Removed from bookmarks."
  end

  private

  def set_article = @article = Article.published.find_by!(slug: params[:article_slug])
end
