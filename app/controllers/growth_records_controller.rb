class GrowthRecordsController < ApplicationController
  before_action :require_parent!
  before_action :set_child

  def index
    @records = @child.growth_records.to_a
    @record = @child.growth_records.new(measured_on: Date.current)
  end

  def create
    @record = @child.growth_records.new(params.require(:growth_record).permit(:measured_on, :weight_kg, :height_cm, :head_cm))
    if @record.save
      redirect_to child_growth_records_path(@child), notice: "Measurement saved."
    else
      @records = @child.growth_records.reload.to_a
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @child.growth_records.find(params[:id]).destroy
    redirect_to child_growth_records_path(@child), notice: "Measurement removed."
  end

  private

  def set_child = @child = current_user.children.find(params[:child_id])
end
