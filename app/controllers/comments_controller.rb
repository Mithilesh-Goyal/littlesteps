class CommentsController < ApplicationController
  before_action :require_parent!
  def create
    post = Post.approved.find(params[:post_id])
    c = post.comments.new(params.require(:comment).permit(:body).merge(user: current_user))
    if c.save then redirect_to post_path(post), notice: "Comment added."
    else redirect_to post_path(post), alert: c.errors.full_messages.to_sentence
    end
  end
end
