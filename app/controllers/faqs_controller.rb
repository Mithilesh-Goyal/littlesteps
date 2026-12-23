class FaqsController < ApplicationController
  layout -> { current_user&.parent? ? "application" : "public" }
  def index = @faqs = Faq.published
end
