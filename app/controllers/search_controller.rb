class SearchController < ApplicationController
  before_action :require_parent!
  def index
    @q = params[:q].to_s.strip.first(80)
    return if @q.length < 2
    @articles = Article.published.search(@q).newest.limit(30)
    @recipes = Recipe.published.where("title_en ILIKE :t OR title_hi ILIKE :t OR ingredients ILIKE :t", t: "%#{Recipe.sanitize_sql_like(@q)}%").limit(10)
    @faqs = Faq.published.where("question_en ILIKE :t OR answer_en ILIKE :t", t: "%#{Faq.sanitize_sql_like(@q)}%").limit(5)
  end
end
