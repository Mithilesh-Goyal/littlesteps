class ChildLogsController < ApplicationController
  before_action :require_parent!
  before_action :set_child

  def index
    @kind = ChildLog::KINDS.include?(params[:kind]) ? params[:kind] : "food"
    @logs = @child.child_logs.of_kind(@kind).order(logged_at: :desc).limit(60)
    @log = @child.child_logs.new(kind: @kind, logged_at: Time.current)
    @sleep_week = @child.child_logs.of_kind("sleep").where(logged_at: 7.days.ago..).sum(:minutes) / 60.0 if @kind == "sleep"
  end

  def create
    @log = @child.child_logs.new(params.require(:child_log).permit(:kind, :logged_at, :title, :minutes, :notes))
    if @log.save
      redirect_to child_logs_path(@child, kind: @log.kind), notice: "Saved."
    else
      @kind = @log.kind.presence_in(ChildLog::KINDS) || "food"
      @logs = @child.child_logs.of_kind(@kind).order(logged_at: :desc).limit(60)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    l = @child.child_logs.find(params[:id])
    l.destroy
    redirect_to child_logs_path(@child, kind: l.kind), notice: "Entry removed."
  end

  private

  def set_child = @child = current_user.children.find(params[:child_id])
end
