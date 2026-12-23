class Admin::ReviewsController < Admin::BaseController
  def index = @reviews = Review.includes(:user).order(created_at: :desc).limit(100)

  def update
    r = Review.find(params[:id])
    r.update!(approved: !r.approved)
    redirect_to admin_reviews_path, notice: r.approved ? "Review published." : "Review hidden."
  end

  def destroy
    Review.find(params[:id]).destroy
    redirect_to admin_reviews_path, notice: "Review deleted."
  end
end
