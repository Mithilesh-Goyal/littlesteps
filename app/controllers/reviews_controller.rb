class ReviewsController < ApplicationController
  before_action :require_parent!
  def create
    c = current_user.consultations.find(params[:consultation_id])
    r = c.reviews.find_or_initialize_by(user: current_user)
    r.assign_attributes(params.require(:review).permit(:rating, :comment))
    if r.save
      redirect_to chat_path(c), notice: "Thank you for your feedback!"
    else
      redirect_to chat_path(c), alert: r.errors.full_messages.to_sentence
    end
  end
end
