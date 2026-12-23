class ApplicationController < ActionController::Base
  before_action :set_locale
  before_action :touch_last_seen
  before_action :configure_permitted_parameters, if: :devise_controller?
  helper_method :current_child, :unread_notification_count, :unread_chat_count, :paginate_info

  rescue_from ActiveRecord::RecordNotFound do
    respond_to do |f|
      f.html { render "pages/not_found", status: :not_found, layout: (current_user&.admin? ? "admin" : "application") }
      f.any { head :not_found }
    end
  end

  protected

  def require_parent!
    authenticate_user!
    return unless current_user.admin?
    redirect_to admin_root_path, alert: "You're signed in as admin. Parent pages (child profiles, checkout, etc.) are only for parent accounts — use a separate parent account for that."
  end

  def after_sign_in_path_for(user)
    stored_location_for(user) || (user.admin? ? admin_root_path : root_path)
  end

  def after_sign_out_path_for(_scope) = root_path

  def set_locale
    loc = (current_user&.locale || session[:locale]).to_s
    I18n.locale = I18n.available_locales.map(&:to_s).include?(loc) ? loc : I18n.default_locale
  end

  def touch_last_seen
    return unless current_user
    current_user.update_column(:last_seen_at, Time.current) if current_user.last_seen_at.nil? || current_user.last_seen_at < 1.minute.ago
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[name email phone consent locale relation])
  end

  # The child shown across the app (stored in session, validated against ownership).
  def current_child
    return nil unless current_user&.parent?
    @current_child ||= current_user.children.find_by(id: session[:child_id]) || current_user.children.order(:created_at).first
  end

  def unread_notification_count = current_user ? current_user.notifications.unread.count : 0

  def unread_chat_count
    return 0 unless current_user
    ids = current_user.admin? ? Consultation.open_now.select(:id) : current_user.consultations.select(:id)
    Message.where(consultation_id: ids, read_at: nil, kind: %w[text image document voice]).where.not(sender_id: current_user.id).count
  end

  PER_PAGE = 20
  def paginate_info(scope, per: PER_PAGE)
    page = [ params[:page].to_i, 1 ].max
    total = scope.count
    pages = [ (total / per.to_f).ceil, 1 ].max
    page = [ page, pages ].min
    [ scope.offset((page - 1) * per).limit(per), { page: page, pages: pages, total: total } ]
  end
end
