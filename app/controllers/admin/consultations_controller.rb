class Admin::ConsultationsController < Admin::BaseController
  def index
    scope = Consultation.includes(:user, :package, :child).order(created_at: :desc)
    scope = scope.open_now if params[:status] == "active"
    scope = scope.completed if params[:status] == "ended"
    @consultations, @page = paginate_info(scope)
  end

  def close
    c = Consultation.find(params[:id])
    c.close!(by: current_user)
    redirect_to admin_consultations_path, notice: "Consultation closed."
  end
end
