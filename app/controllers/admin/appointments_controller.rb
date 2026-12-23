class Admin::AppointmentsController < Admin::BaseController
  def index = @appointments = Appointment.includes(:user, :child).order(scheduled_at: :desc).limit(100)

  def update
    a = Appointment.find(params[:id])
    status = params[:status].to_s
    if Appointment::STATUSES.include?(status)
      a.update!(status: status)
      Notification.deliver(a.user, title: "Appointment #{status}", body: a.scheduled_at.strftime("%d %b %Y, %I:%M %p"), kind: "consultation", url: "/appointments") if %w[confirmed cancelled].include?(status)
    end
    redirect_to admin_appointments_path, notice: "Appointment #{a.status}."
  end
end
