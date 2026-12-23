class LibraryController < ApplicationController
  before_action :require_parent!
  def index
    @kind = Article::KINDS.include?(params[:kind]) ? params[:kind] : nil
    scope = Article.published
    scope = scope.where(kind: @kind) if @kind
    @articles, @page = paginate_info(scope.newest, per: 18)
    @counts = Article.published.group(:kind).count
  end
end
