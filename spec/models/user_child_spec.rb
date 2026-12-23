require "rails_helper"

RSpec.describe User do
  it "accepts a mobile number alone and normalises it" do
    u = User.new(name: "A", phone: "98765 43210", password: "password123", consent: "1")
    expect(u).to be_valid
    u.valid?
    expect(u.phone).to eq("+919876543210")
  end

  it "requires email or phone, and consent" do
    expect(User.new(name: "A", password: "password123", consent: "1")).not_to be_valid
    u = User.new(name: "A", email: "a@b.co", password: "password123")
    expect(u).not_to be_valid
    expect(u.errors[:consent]).to be_present
  end

  it "finds users by email or phone for login" do
    u = create(:user, email: "x@example.com", phone: "9876543210")
    expect(User.find_for_database_authentication(login: "X@example.com")).to eq(u)
    expect(User.find_for_database_authentication(login: "+91 98765-43210")).to eq(u)
  end

  it "issues referral coupons to both parties" do
    a = create(:user)
    b = create(:user, referred_by: a)
    expect(Coupon.where(owner: [ a, b ]).count).to eq(2)
  end

  it "erases personal data on anonymize! but keeps payment rows" do
    pay = create(:payment)
    u = pay.user
    pay.complete!(razorpay_payment_id: "pay_x")
    u.anonymize!
    expect(u.reload).to have_attributes(name: "Deleted user", email: nil, active: false)
    expect(Child.where(user_id: u.id)).to be_empty
    expect(Message.joins(:consultation).where(consultations: { user_id: u.id })).to be_empty
    expect(pay.reload).to have_attributes(buyer_name: "Deleted user", buyer_email: nil, status: "paid")
  end
end

RSpec.describe Child do
  it "calculates age and schedules vaccination reminders" do
    c = create(:child, date_of_birth: 8.months.ago.to_date)
    expect(c.age_months).to eq(8)
    expect(c.age_group[:key]).to eq("infant")
    expect(c.vaccinations.pluck(:name)).to include("BCG", "Measles–Rubella (MR) 1")
  end

  it "rejects future birth dates" do
    expect(build(:child, date_of_birth: 1.day.from_now.to_date)).not_to be_valid
  end

  it "stores medical history encrypted at rest" do
    c = create(:child, medical_history: "private note")
    raw = Child.connection.select_value("SELECT medical_history FROM children WHERE id = #{c.id}")
    expect(raw).not_to include("private note")
    expect(c.reload.medical_history).to eq("private note")
  end
end
