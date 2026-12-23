FactoryBot.define do
  factory :user do
    sequence(:name) { |n| "Parent #{n}" }
    sequence(:email) { |n| "parent#{n}@example.com" }
    password { "correct-horse-1" }
    consent { "1" }
    role { "parent" }
    factory(:admin) { role { "admin" } }
  end

  factory :child do
    user
    name { "Anaya" }
    date_of_birth { 8.months.ago.to_date }
    gender { "girl" }
  end

  factory :package do
    sequence(:name) { |n| "Plan #{n}" }
    price_paise { 19900 }
    validity_days { 7 }
  end

  factory :payment do
    user
    package
    child { association :child, user: user }
    amount_paise { 19900 }
    sequence(:razorpay_order_id) { |n| "order_#{n}" }
  end
end
