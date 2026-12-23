class ChatsController < ApplicationController
  before_action :require_parent!
  before_action :set_consultation, only: [ :show, :close, :read ]

  def index
    @consultations = current_user.consultations.includes(:package, :child).newest
    return if @consultations.any?
    redirect_to packages_path, notice: "Choose a consultation package to start chatting with the expert."
  end

  def show
    @consultation.mark_read_for!(current_user)
    @q = params[:q].to_s.strip.first(60)
    scope = @consultation.messages.includes(:sender, file_attachment: :blob).chronological
    scope = scope.search(@q) if @q.present?
    @messages = scope.last(200)
    @viewer = current_user
    @review = @consultation.reviews.find_by(user: current_user)
  end

  def close
    @consultation.close!(by: current_user)
    redirect_to chat_path(@consultation), notice: "Consultation closed. You can still read the history."
  end

  def read
    @consultation.mark_read_for!(current_user)
    head :no_content
  end

  private

  def set_consultation = @consultation = current_user.consultations.find(params[:id])
end
