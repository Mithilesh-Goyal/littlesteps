class VaccinationsController < ApplicationController
  before_action :require_parent!
  before_action :set_child

  def index = @vaccinations = @child.vaccinations

  def create
    v = @child.vaccinations.new(params.require(:vaccination).permit(:name, :due_on, :notes))
    if v.save then redirect_to child_vaccinations_path(@child), notice: "Vaccination added."
    else redirect_to child_vaccinations_path(@child), alert: v.errors.full_messages.to_sentence
    end
  end

  def update
    v = @child.vaccinations.find(params[:id])
    given = params.dig(:vaccination, :given_on)
    v.update!(given_on: given.present? ? Date.parse(given) : nil)
    redirect_to child_vaccinations_path(@child), notice: given.present? ? "Marked as given." : "Marked as not given."
  rescue Date::Error
    redirect_to child_vaccinations_path(@child), alert: "Invalid date."
  end

  private

  def set_child = @child = current_user.children.find(params[:child_id])
end
