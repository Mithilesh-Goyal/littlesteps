# Lets a free external scheduler (cron-job.org, GitHub Actions, Render cron) trigger the daily jobs
# on hosts without a built-in scheduler. Disabled unless CRON_TOKEN is set.
class Internal::CronController < ActionController::Base
  skip_forgery_protection

  TASKS = {
    "daily" => -> { DailyRemindersJob.perform_later },
    "purge" => -> { ActiveStorage::Blob.unattached.where(created_at: ..2.days.ago).find_each(&:purge_later) }
  }.freeze

  def run
    expected = ENV["CRON_TOKEN"].to_s
    given = request.headers["Authorization"].to_s.delete_prefix("Bearer ")
    return head :not_found if expected.blank?
    return head :unauthorized unless ActiveSupport::SecurityUtils.secure_compare(expected, given)
    task = TASKS[params[:task]]
    return head :not_found unless task
    task.call
    render json: { ok: true, task: params[:task] }
  end
end
