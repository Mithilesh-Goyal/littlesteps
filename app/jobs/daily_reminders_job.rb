# Run once a day (see `rake reminders:daily`). Idempotent per day.
class DailyRemindersJob < ApplicationJob
  queue_as :default

  def perform(today = Date.current)
    Consultation.expire_and_remind!
    vaccination_reminders(today)
    daily_tips(today)
    milestone_checks(today)
    followups(today)
    doctor_visits(today)
  end

  private

  def once_today?(user, kind, today, marker)
    user.notifications.where(kind: kind).where("created_at >= ?", today.beginning_of_day).where("title LIKE ?", "%#{marker}%").exists?
  end

  def vaccination_reminders(today)
    Vaccination.pending.where(due_on: today..(today + 7)).where("reminded_at IS NULL OR reminded_at < ?", 3.days.ago).includes(child: :user).find_each do |v|
      Notification.deliver(v.child.user, title: "Vaccination due: #{v.name}", body: "#{v.child.name}'s #{v.name} is due on #{v.due_on.strftime('%d %b')}. Confirm the exact schedule with your paediatrician.",
                           kind: "vaccination", url: "/children/#{v.child_id}/vaccinations")
      v.update_column(:reminded_at, Time.current)
    end
  end

  def daily_tips(today)
    User.parents.where(active: true).joins(:children).distinct.find_each do |u|
      next if once_today?(u, "tip", today, "Today's tip")
      child = u.children.order(:date_of_birth).last
      tip = DailyTip.for_today("tip", child.age_months, today)
      next unless tip
      Notification.deliver(u, title: "Today's tip for #{child.name}", body: tip.text_en.truncate(110), kind: "tip", url: "/")
    end
  end

  MILESTONE_MONTHS = [ 1, 2, 3, 4, 6, 9, 12, 15, 18, 24, 36 ].freeze
  def milestone_checks(today)
    Child.includes(:user).find_each do |c|
      next unless MILESTONE_MONTHS.include?(c.age_months) && c.date_of_birth.day == today.day
      Notification.deliver(c.user, title: "#{c.name} is #{c.age_months} months old 🎉", body: "Check the milestone tracker for what to look for this month.", kind: "milestone", url: "/children/#{c.id}/milestones")
    end
  end

  def followups(today)
    Consultation.where(status: "closed").where(closed_at: (today - 7).all_day).includes(:user).find_each do |c|
      Notification.deliver(c.user, title: "How is everything going?", body: "It's been a week since your consultation. Need a follow-up? We're here.", kind: "followup", url: "/packages")
    end
  end

  def doctor_visits(today)
    ChildLog.of_kind("doctor").where(logged_at: (today + 1).all_day).includes(child: :user).find_each do |l|
      Notification.deliver(l.child.user, title: "Doctor visit tomorrow: #{l.title}", body: "For #{l.child.name} at #{l.logged_at.strftime('%I:%M %p')}.", kind: "general", url: "/children/#{l.child_id}/logs?kind=doctor")
    end
  end
end
