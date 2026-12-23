class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [ :show, :block, :unblock, :process_deletion ]

  def index
    scope = User.parents.order(created_at: :desc)
    scope = scope.where("name ILIKE :q OR email ILIKE :q OR phone ILIKE :q", q: "%#{User.sanitize_sql_like(params[:q])}%") if params[:q].present?
    scope = scope.where(active: false) if params[:status] == "blocked"
    scope = scope.where.not(deletion_requested_at: nil) if params[:status] == "deletion"
    @users, @page = paginate_info(scope)
  end

  def show
    @children = @user.children.order(:created_at)
    @consultations = @user.consultations.includes(:package).newest
    @payments = @user.payments.includes(:package).newest
  end

  def block
    @user.update!(active: false)
    redirect_to admin_user_path(@user), notice: "#{@user.name} has been deactivated and signed out of future access."
  end

  def unblock
    @user.update!(active: true)
    redirect_to admin_user_path(@user), notice: "#{@user.name} is active again."
  end

  def process_deletion
    return redirect_to(admin_user_path(@user), alert: "No deletion request on file.") unless @user.deletion_requested_at
    @user.anonymize!
    redirect_to admin_users_path, notice: "User data erased. Payment records were kept without personal details for accounting."
  end

  private

  def set_user = @user = User.parents.find(params[:id])
end
