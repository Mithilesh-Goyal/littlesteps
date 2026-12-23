class Admin::PostsController < Admin::BaseController
  def index = @posts = Post.includes(:user, :comments).order(Arel.sql("status = 'pending' DESC"), created_at: :desc).limit(100)

  def update
    p = Post.find(params[:id])
    status = params[:status].to_s
    p.update!(status: status) if Post::STATUSES.include?(status)
    redirect_to admin_posts_path, notice: "Post #{p.status}."
  end

  def destroy
    Post.find(params[:id]).destroy
    redirect_to admin_posts_path, notice: "Post deleted."
  end
end
