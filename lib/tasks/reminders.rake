namespace :reminders do
  desc "Send vaccination, tip, milestone, follow-up and expiry notifications (schedule daily via cron)"
  task daily: :environment do
    DailyRemindersJob.perform_now
  end
end

namespace :storage do
  desc "Delete uploads that never got attached (e.g. rejected chat files). Run daily."
  task purge_unattached: :environment do
    n = 0
    ActiveStorage::Blob.unattached.where(created_at: ..2.days.ago).find_each { |b| b.purge; n += 1 }
    puts "Purged #{n} unattached blobs"
  end
end
