class ChildrenController < ApplicationController
  before_action :require_parent!
  before_action :set_child, only: [ :show, :edit, :update, :destroy, :select, :plans, :report ]

  def index
    return redirect_to(new_child_path) if current_user.children.empty?
    @children = current_user.children.order(:created_at)
    @child = current_child
    prepare_dashboard
    render :show
  end

  def show
    session[:child_id] = @child.id
    @children = current_user.children.order(:created_at)
    prepare_dashboard
  end

  def new
    @child = current_user.children.new(gender: "girl")
  end

  def create
    @child = current_user.children.new(child_params)
    if @child.save
      session[:child_id] = @child.id
      redirect_to child_path(@child), notice: "#{@child.name}'s profile is ready. Vaccination reminders have been scheduled."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @child.update(child_params)
      redirect_to child_path(@child), notice: "Profile updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @child.destroy
    session.delete(:child_id)
    redirect_to children_path, notice: "Profile deleted along with all of its records."
  end

  def select
    session[:child_id] = @child.id
    redirect_back fallback_location: root_path
  end

  def plans
    @plan = PlanBuilder.new(@child).call
  end

  def report
    @records = @child.growth_records
    @milestones = @child.child_milestones.includes(:milestone).order(:achieved_on)
    @vaccinations = @child.vaccinations
    render layout: "print"
  end

  private

  def set_child = @child = current_user.children.find(params[:id])

  def child_params
    p = params.require(:child).permit(:name, :date_of_birth, :gender, :birth_weight_kg, :birth_height_cm, :birth_details,
                                       :feeding_habits, :sleep_routine, :allergies, :medical_history, :photo)
    if p[:photo].present? && (!p[:photo].content_type.to_s.in?(Message::IMAGE_TYPES) || p[:photo].size > 3.megabytes)
      p.delete(:photo)
      flash.now[:alert] = "Photo must be an image under 3 MB — it was skipped."
    end
    p
  end

  def prepare_dashboard
    @records = @child.growth_records.to_a
    @next_vaccine = @child.next_vaccination
    @achieved = @child.child_milestones.count
    @milestone_total = Milestone.where("age_months <= ?", @child.age_months + 3).count
    @recent_logs = @child.child_logs.recent.limit(5)
  end
end
