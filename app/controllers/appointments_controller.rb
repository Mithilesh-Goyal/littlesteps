class AppointmentsController < ApplicationController
  before_action :require_parent!

  def index = @appointments = current_user.appointments.includes(:child).order(scheduled_at: :desc)

  def new
    @appointment = current_user.appointments.new(scheduled_at: 1.day.from_now.change(min: 0), child: current_child)
  end

  def create
    @appointment = current_user.appointments.new(params.require(:appointment).permit(:scheduled_at, :mode, :notes, :child_id))
    @appointment.child = current_user.children.find_by(id: @appointment.child_id)
    @appointment.consultation = current_user.consultations.open_now.first
    if @appointment.save
      User.admins.find_each { |a| Notification.deliver(a, title: "Appointment requested", body: "#{current_user.name} — #{@appointment.scheduled_at.strftime('%d %b %I:%M %p')}", kind: "consultation", url: "/admin/appointments", push: false) }
      redirect_to appointments_path, notice: "Request sent. You'll be notified when the expert confirms."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def cancel
    a = current_user.appointments.find(params[:id])
    a.update!(status: "cancelled") if %w[requested confirmed].include?(a.status)
    redirect_to appointments_path, notice: "Appointment cancelled."
  end
end
