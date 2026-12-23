class Admin::ChildrenController < Admin::BaseController
  def index
    scope = Child.includes(:user).order(created_at: :desc)
    scope = scope.where("name ILIKE ?", "%#{Child.sanitize_sql_like(params[:q])}%") if params[:q].present?
    @children, @page = paginate_info(scope)
  end

  def show
    @child = Child.find(params[:id])
    @records = @child.growth_records.to_a
    @milestones = @child.child_milestones.includes(:milestone)
    @consultations = @child.consultations.includes(:package).newest
  end
end
