class Admin::ChatsController < Admin::BaseController
  def index
    @filter = %w[pending active closed].include?(params[:filter]) ? params[:filter] : "all"
    scope = Consultation.includes(:user, :child, :package).newest
    scope = scope.open_now if @filter == "active" || @filter == "pending"
    scope = scope.completed if @filter == "closed"
    @consultations = scope.limit(100).to_a
    @consultations.select!(&:pending_reply?) if @filter == "pending"
  end

  def show
    @consultation = Consultation.find(params[:id])
    @consultation.mark_read_for!(current_user)
    @q = params[:q].to_s.strip.first(60)
    scope = @consultation.messages.includes(:sender, file_attachment: :blob).chronological
    scope = scope.search(@q) if @q.present?
    @messages = scope.last(300)
    @viewer = current_user
    @child = @consultation.child
    @history = @consultation.user.consultations.where.not(id: @consultation.id).includes(:package).newest.limit(5)
  end

  def close
    c = Consultation.find(params[:id])
    c.close!(by: current_user)
    redirect_to admin_chat_path(c), notice: "Consultation marked as completed."
  end

  def read
    Consultation.find(params[:id]).mark_read_for!(current_user)
    head :no_content
  end
end
