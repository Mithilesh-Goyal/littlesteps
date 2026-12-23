require "rails_helper"

RSpec.describe "Access control", type: :request do
  let!(:admin) { create(:admin) }
  let(:parent) { create(:user) }

  it "keeps parents out of every admin area" do
    sign_in parent
    %w[/admin /admin/users /admin/payments /admin/articles /admin/chats /admin/settings /admin/reports].each do |path|
      get path
      expect(response).to redirect_to(root_path), "#{path} was reachable by a parent"
    end
  end

  it "requires login for the parent app" do
    %w[/child /chats /profile /packages /notifications].each do |path|
      get path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  it "blocks admin-only writes from parents" do
    sign_in parent
    post admin_packages_path, params: { package: { name: "Hack", price_rupees: 1, validity_days: 1 } }
    expect(Package.where(name: "Hack")).to be_empty
    patch block_admin_user_path(admin)
    expect(admin.reload.active).to be true
  end

  it "scopes children to their owner" do
    child = create(:child)
    sign_in parent
    get child_path(child); expect(response).to have_http_status(:not_found)
    get child_growth_records_path(child); expect(response).to have_http_status(:not_found)
  end

  it "does not let a blocked user sign in" do
    parent.update!(active: false)
    post user_session_path, params: { user: { login: parent.email, password: "correct-horse-1" } }
    expect(response).not_to redirect_to(root_path)
    get chats_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "rejects non-admin accounts on the admin sign-in portal" do
    post user_session_path, params: { portal: "admin", user: { login: parent.email, password: "correct-horse-1" } }
    expect(response).to have_http_status(:unprocessable_entity)
    get admin_root_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "does not allow self-registration as admin" do
    post user_registration_path, params: { user: { name: "Eve", email: "eve@example.com", password: "password123", password_confirmation: "password123", consent: "1", role: "admin" } }
    expect(User.find_by(email: "eve@example.com")&.role).to eq("parent")
  end
end

RSpec.describe "Admin operations", type: :request do
  let!(:admin) { create(:admin) }
  before { sign_in admin }

  it "edits package pricing" do
    pkg = create(:package)
    patch admin_package_path(pkg), params: { package: { price_rupees: "249", validity_days: 10 } }
    expect(pkg.reload).to have_attributes(price_paise: 24900, validity_days: 10)
  end

  it "blocks and reactivates a parent" do
    u = create(:user)
    patch block_admin_user_path(u); expect(u.reload.active).to be false
    patch unblock_admin_user_path(u); expect(u.reload.active).to be true
  end

  it "erases a user who requested deletion" do
    u = create(:user); create(:child, user: u)
    u.request_deletion!
    post process_deletion_admin_user_path(u)
    expect(u.reload.anonymized_at).to be_present
    expect(Child.where(user_id: u.id)).to be_empty
  end

  it "issues refunds through Razorpay and records them" do
    pay = create(:payment, razorpay_order_id: "order_R1"); pay.complete!(razorpay_payment_id: "pay_R1")
    allow(RazorpayClient).to receive(:refund).and_return({ "id" => "rfnd_9" })
    post refund_admin_payment_path(pay), params: { reason: "duplicate" }
    expect(pay.reload).to have_attributes(status: "refunded", razorpay_refund_id: "rfnd_9", refunded_paise: 19900)
  end

  it "creates and publishes an article" do
    post admin_articles_path, params: { article: { title_en: "Test guide", kind: "article", body_en: "## Hi", published: "1", min_month: 0, max_month: 12 } }
    expect(Article.find_by(slug: "test-guide")).to be_published
  end

  it "broadcasts a notification" do
    create(:user); create(:user)
    post admin_notifications_path, params: { title: "Hello", audience: "all" }
    expect(Notification.where(title: "Hello").count).to eq(2)
  end
end

RSpec.describe "Parent flows", type: :request do
  let(:parent) { create(:user) }
  before { sign_in parent }

  it "creates a child, tracks growth and marks a vaccine" do
    post children_path, params: { child: { name: "Ria", date_of_birth: 3.months.ago.to_date, gender: "girl" } }
    child = parent.children.last
    expect(child).to be_present
    post child_growth_records_path(child), params: { growth_record: { measured_on: Date.current, weight_kg: 5.8, height_cm: 60 } }
    expect(child.growth_records.count).to eq(1)
    v = child.vaccinations.first
    patch child_vaccination_path(child, v), params: { vaccination: { given_on: Date.current } }
    expect(v.reload.given_on).to eq(Date.current)
    get child_path(child); expect(response.body).to include("5.8")
  end

  it "rejects impossible growth values" do
    child = create(:child, user: parent)
    post child_growth_records_path(child), params: { growth_record: { measured_on: Date.current, weight_kg: 900 } }
    expect(child.growth_records.count).to eq(0)
  end

  it "renders the personalised home with age-matched tips" do
    create(:child, user: parent)
    DailyTip.create!(kind: "tip", text_en: "Offer messy finger foods", min_month: 6, max_month: 12)
    get root_path
    expect(response.body).to include("Offer messy finger foods")
  end

  it "bookmarks and unbookmarks an article" do
    a = Article.create!(title_en: "Sleep", published: true)
    post article_bookmark_path(a); expect(parent.bookmarks.count).to eq(1)
    delete article_bookmark_path(a); expect(parent.bookmarks.count).to eq(0)
  end

  it "does not show unpublished content" do
    a = Article.create!(title_en: "Draft", published: false)
    get article_path(a); expect(response).to have_http_status(:not_found)
  end

  it "records a deletion request" do
    post request_deletion_profile_path
    expect(parent.reload.deletion_requested_at).to be_present
  end

  it "switches language" do
    patch locale_path(:hi)
    expect(parent.reload.locale).to eq("hi")
    get root_path; expect(response.body).to include("नमस्ते")
  end
end

RSpec.describe "Uploads", type: :request do
  let(:png) { "\x89PNG\r\n\x1a\n".b + "\x00" * 40 }

  it "accepts a child photo and rejects a non-image" do
    parent = create(:user); sign_in parent
    good = Rack::Test::UploadedFile.new(StringIO.new(png), "image/png", original_filename: "p.png")
    post children_path, params: { child: { name: "Ria", date_of_birth: 3.months.ago.to_date, gender: "girl", photo: good } }
    expect(parent.children.last.photo).to be_attached
    bad = Rack::Test::UploadedFile.new(StringIO.new("<script>alert(1)</script>"), "text/html", original_filename: "x.html")
    post children_path, params: { child: { name: "Sam", date_of_birth: 3.months.ago.to_date, gender: "boy", photo: bad } }
    expect(parent.children.find_by(name: "Sam").photo).not_to be_attached
  end

  it "validates admin article uploads" do
    sign_in create(:admin)
    bad = Rack::Test::UploadedFile.new(StringIO.new("MZ exe"), "image/png", original_filename: "c.png")
    post admin_articles_path, params: { article: { title_en: "Bad cover", kind: "article", cover: bad } }
    expect(Article.find_by(slug: "bad-cover")).to be_nil
  end
end

RSpec.describe "Admin / parent separation", type: :request do
  let(:admin) { create(:admin) }
  before { sign_in admin }

  it "keeps an admin out of every parent page and action, with an explanation" do
    get new_child_path
    expect(response).to redirect_to(admin_root_path)
    expect(flash[:alert]).to match(/only for parent accounts/)
    %w[/child /chats /packages /payments /profile /appointments /bookmarks /community /quizzes].each do |path|
      get path
      expect(response).to redirect_to(admin_root_path), "#{path} was reachable by an admin"
    end
    get root_path
    expect(response).to redirect_to(admin_root_path)
  end

  it "does not let an admin create a child profile" do
    expect {
      post children_path, params: { child: { name: "X", date_of_birth: 1.month.ago.to_date, gender: "boy" } }
    }.not_to change(Child, :count)
  end

  it "does not let an admin buy a package" do
    pkg = create(:package)
    expect { post checkout_path, params: { package_id: pkg.id } }.not_to change(Payment, :count)
  end

  it "refuses child data on an admin account at the model level" do
    child = Child.new(user: admin, name: "X", date_of_birth: 1.month.ago.to_date, gender: "boy")
    expect(child).not_to be_valid
    expect(child.errors.full_messages.to_sentence).to match(/parent accounts/)
  end

  it "shows admins child profiles read-only in the admin area" do
    child = create(:child)
    get admin_child_path(child)
    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("Edit profile")
    patch child_path(child), params: { child: { name: "Hacked" } }
    expect(child.reload.name).not_to eq("Hacked")
  end
end

RSpec.describe "Internal cron endpoint", type: :request do
  it "is disabled without CRON_TOKEN, and rejects wrong tokens" do
    post internal_cron_path(task: "daily"); expect(response).to have_http_status(:not_found)
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("CRON_TOKEN").and_return("s3cret")
    post internal_cron_path(task: "daily"), headers: { "Authorization" => "Bearer nope" }
    expect(response).to have_http_status(:unauthorized)
  end

  it "runs the daily job with the right token" do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("CRON_TOKEN").and_return("s3cret")
    expect { post internal_cron_path(task: "daily"), headers: { "Authorization" => "Bearer s3cret" } }.to have_enqueued_job(DailyRemindersJob)
    expect(response).to have_http_status(:ok)
    post internal_cron_path(task: "bogus"), headers: { "Authorization" => "Bearer s3cret" }
    expect(response).to have_http_status(:not_found)
  end
end
