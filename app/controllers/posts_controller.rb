class PostsController < ApplicationController
  before_action :require_parent!

  def index
    @posts = Post.approved.includes(:user).limit(50)
    @mine_pending = current_user.posts.where(status: "pending")
  end

  def show
    @post = Post.approved.find(params[:id])
    @comments = @post.comments.visible.includes(:user)
  end

  def new = @post = Post.new

  def create
    @post = current_user.posts.new(params.require(:post).permit(:title, :body))
    if @post.save
      User.admins.find_each { |a| Notification.deliver(a, title: "Community post awaiting review", body: @post.title, kind: "general", url: "/admin/community", push: false) }
      redirect_to posts_path, notice: "Thanks! Your post will appear once a moderator approves it."
    else
      render :new, status: :unprocessable_entity
    end
  end
end
