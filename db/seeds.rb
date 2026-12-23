# Idempotent. Run with `bin/rails db:seed`. Content lives in db/seeds/*.rb.
def category(slug, group, en, hi, icon, pos)
  Category.find_or_initialize_by(slug: slug).tap { |c| c.update!(group_key: group, name_en: en, name_hi: hi, icon: icon, position: pos) }
end

def article(cat, kind, title, min, max, summary, body, hi: nil, featured: false)
  c = Category.find_by!(slug: cat)
  slug = title.parameterize
  Article.find_or_initialize_by(slug: slug).tap do |a|
    a.update!(category: c, kind: kind, title_en: title, title_hi: hi, summary_en: summary, body_en: body.strip, min_month: min, max_month: max,
              published: true, featured: featured)
  end
end

Dir[Rails.root.join("db/seeds/*.rb")].sort.each { |f| load f }

# Admin account: set ADMIN_EMAIL + ADMIN_PASSWORD (required in production). Development gets a documented default.
admin_email = ENV["ADMIN_EMAIL"].presence || (Rails.env.production? ? nil : "admin@littlesteps.test")
admin_pass = ENV["ADMIN_PASSWORD"].presence || (Rails.env.production? ? nil : "admin-password-123")
if admin_email && admin_pass
  u = User.find_or_initialize_by(email: admin_email)
  if u.new_record?
    u.assign_attributes(name: ENV.fetch("ADMIN_NAME", "Dr. Sarika Goyal"), role: "admin", password: admin_pass, password_confirmation: admin_pass, consent_at: Time.current)
    u.save!
    puts "Created admin #{admin_email}"
  end
else
  puts "Skipped admin creation — set ADMIN_EMAIL and ADMIN_PASSWORD"
end
puts "Seeded: #{Category.count} categories, #{Article.count} articles, #{Recipe.count} recipes, #{DailyTip.count} tips, #{Milestone.count} milestones"
