class PagesController < ApplicationController
  layout :pick_layout
  def privacy; end
  def terms; end
  def disclaimer; end
  def emergency; end

  private

  def pick_layout = current_user&.parent? ? "application" : "public"
end
