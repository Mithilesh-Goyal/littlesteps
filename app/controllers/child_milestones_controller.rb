class ChildMilestonesController < ApplicationController
  before_action :require_parent!
  before_action :set_child

  def index
    @achieved = @child.child_milestones.index_by(&:milestone_id)
    upto = @child.age_months + 6
    @milestones = Milestone.where("age_months <= ?", upto).order(:age_months, :area)
    @by_age = @milestones.group_by(&:age_months)
    @upcoming = Milestone.where(age_months: (@child.age_months + 1)..(@child.age_months + 6)).order(:age_months)
  end

  def create
    m = Milestone.find(params[:milestone_id])
    cm = @child.child_milestones.find_or_initialize_by(milestone: m)
    cm.achieved_on = (Date.parse(params[:achieved_on].to_s) rescue Date.current)
    cm.save ? redirect_to(child_milestones_path(@child), notice: "Milestone recorded 🎉") : redirect_to(child_milestones_path(@child), alert: cm.errors.full_messages.to_sentence)
  end

  def destroy
    @child.child_milestones.find(params[:id]).destroy
    redirect_to child_milestones_path(@child), notice: "Milestone un-marked."
  end

  private

  def set_child = @child = current_user.children.find(params[:child_id])
end
