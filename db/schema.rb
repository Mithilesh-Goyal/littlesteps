# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_23_064746) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "appointments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "child_id"
    t.bigint "consultation_id"
    t.datetime "scheduled_at", null: false
    t.string "mode", default: "chat", null: false
    t.text "notes"
    t.string "status", default: "requested", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id"], name: "index_appointments_on_child_id"
    t.index ["consultation_id"], name: "index_appointments_on_consultation_id"
    t.index ["user_id"], name: "index_appointments_on_user_id"
  end

  create_table "articles", force: :cascade do |t|
    t.bigint "category_id"
    t.string "kind", default: "article", null: false
    t.string "slug", null: false
    t.string "title_en", null: false
    t.string "title_hi"
    t.text "summary_en"
    t.text "summary_hi"
    t.text "body_en"
    t.text "body_hi"
    t.string "video_url"
    t.integer "min_month", default: 0, null: false
    t.integer "max_month", default: 144, null: false
    t.boolean "published", default: false, null: false
    t.boolean "featured", default: false, null: false
    t.integer "views_count", default: 0, null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_articles_on_category_id"
    t.index ["published", "kind"], name: "index_articles_on_published_and_kind"
    t.index ["slug"], name: "index_articles_on_slug", unique: true
  end

  create_table "bookmarks", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "article_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["article_id"], name: "index_bookmarks_on_article_id"
    t.index ["user_id", "article_id"], name: "index_bookmarks_on_user_id_and_article_id", unique: true
    t.index ["user_id"], name: "index_bookmarks_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "slug", null: false
    t.string "group_key", null: false
    t.string "name_en", null: false
    t.string "name_hi"
    t.string "icon", default: "🍼"
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "child_logs", force: :cascade do |t|
    t.bigint "child_id", null: false
    t.string "kind", null: false
    t.datetime "logged_at", null: false
    t.string "title", null: false
    t.integer "minutes"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id", "kind", "logged_at"], name: "index_child_logs_on_child_id_and_kind_and_logged_at"
    t.index ["child_id"], name: "index_child_logs_on_child_id"
  end

  create_table "child_milestones", force: :cascade do |t|
    t.bigint "child_id", null: false
    t.bigint "milestone_id", null: false
    t.date "achieved_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id", "milestone_id"], name: "index_child_milestones_on_child_id_and_milestone_id", unique: true
    t.index ["child_id"], name: "index_child_milestones_on_child_id"
    t.index ["milestone_id"], name: "index_child_milestones_on_milestone_id"
  end

  create_table "children", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.date "date_of_birth", null: false
    t.string "gender", null: false
    t.decimal "birth_weight_kg", precision: 5, scale: 2
    t.decimal "birth_height_cm", precision: 5, scale: 1
    t.text "birth_details"
    t.text "feeding_habits"
    t.text "sleep_routine"
    t.text "allergies"
    t.text "medical_history"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_children_on_user_id"
  end

  create_table "comments", force: :cascade do |t|
    t.bigint "post_id", null: false
    t.bigint "user_id", null: false
    t.text "body", null: false
    t.string "status", default: "approved", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_comments_on_post_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "consultations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "child_id"
    t.bigint "package_id", null: false
    t.bigint "payment_id", null: false
    t.string "status", default: "active", null: false
    t.string "topic"
    t.datetime "starts_at", null: false
    t.datetime "expires_at", null: false
    t.datetime "closed_at"
    t.datetime "last_message_at"
    t.datetime "expiry_reminded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id"], name: "index_consultations_on_child_id"
    t.index ["package_id"], name: "index_consultations_on_package_id"
    t.index ["payment_id"], name: "index_consultations_on_payment_id", unique: true
    t.index ["user_id"], name: "index_consultations_on_user_id"
  end

  create_table "coupons", force: :cascade do |t|
    t.string "code", null: false
    t.integer "percent_off", null: false
    t.integer "max_uses"
    t.integer "uses_count", default: 0, null: false
    t.datetime "expires_at"
    t.boolean "active", default: true, null: false
    t.bigint "owner_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_coupons_on_code", unique: true
    t.index ["owner_id"], name: "index_coupons_on_owner_id"
  end

  create_table "daily_tips", force: :cascade do |t|
    t.string "kind", null: false
    t.integer "min_month", default: 0, null: false
    t.integer "max_month", default: 144, null: false
    t.text "text_en", null: false
    t.text "text_hi"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "device_tokens", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "token", null: false
    t.string "platform"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token"], name: "index_device_tokens_on_token", unique: true
    t.index ["user_id"], name: "index_device_tokens_on_user_id"
  end

  create_table "faqs", force: :cascade do |t|
    t.string "question_en", null: false
    t.string "question_hi"
    t.text "answer_en", null: false
    t.text "answer_hi"
    t.integer "position", default: 0
    t.boolean "published", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "growth_records", force: :cascade do |t|
    t.bigint "child_id", null: false
    t.date "measured_on", null: false
    t.decimal "weight_kg", precision: 5, scale: 2
    t.decimal "height_cm", precision: 5, scale: 1
    t.decimal "head_cm", precision: 5, scale: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id"], name: "index_growth_records_on_child_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "consultation_id", null: false
    t.bigint "sender_id", null: false
    t.string "kind", default: "text", null: false
    t.text "body"
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultation_id", "created_at"], name: "index_messages_on_consultation_id_and_created_at"
    t.index ["consultation_id"], name: "index_messages_on_consultation_id"
    t.index ["sender_id"], name: "index_messages_on_sender_id"
  end

  create_table "milestones", force: :cascade do |t|
    t.string "area", null: false
    t.integer "age_months", null: false
    t.string "title_en", null: false
    t.string "title_hi"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "kind", default: "general", null: false
    t.string "title", null: false
    t.text "body"
    t.string "url"
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "packages", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.integer "price_paise", null: false
    t.integer "validity_days", default: 7, null: false
    t.text "features"
    t.boolean "active", default: true, null: false
    t.boolean "highlighted", default: false, null: false
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "package_id", null: false
    t.bigint "child_id"
    t.bigint "coupon_id"
    t.integer "amount_paise", null: false
    t.integer "discount_paise", default: 0, null: false
    t.string "status", default: "created", null: false
    t.string "razorpay_order_id"
    t.string "razorpay_payment_id"
    t.string "razorpay_refund_id"
    t.string "method"
    t.string "invoice_number"
    t.string "buyer_name"
    t.string "buyer_email"
    t.string "buyer_phone"
    t.string "failure_reason"
    t.datetime "paid_at"
    t.datetime "refunded_at"
    t.integer "refunded_paise"
    t.string "refund_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id"], name: "index_payments_on_child_id"
    t.index ["coupon_id"], name: "index_payments_on_coupon_id"
    t.index ["invoice_number"], name: "index_payments_on_invoice_number", unique: true
    t.index ["package_id"], name: "index_payments_on_package_id"
    t.index ["razorpay_order_id"], name: "index_payments_on_razorpay_order_id", unique: true
    t.index ["razorpay_payment_id"], name: "index_payments_on_razorpay_payment_id", unique: true
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "posts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.text "body", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "quiz_attempts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "quiz_id", null: false
    t.integer "score", null: false
    t.integer "total", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quiz_id"], name: "index_quiz_attempts_on_quiz_id"
    t.index ["user_id"], name: "index_quiz_attempts_on_user_id"
  end

  create_table "quizzes", force: :cascade do |t|
    t.string "title_en", null: false
    t.string "title_hi"
    t.integer "min_month", default: 0
    t.integer "max_month", default: 144
    t.jsonb "questions", default: [], null: false
    t.boolean "published", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "recipes", force: :cascade do |t|
    t.string "title_en", null: false
    t.string "title_hi"
    t.string "meal", null: false
    t.integer "min_month", default: 6, null: false
    t.integer "max_month", default: 60, null: false
    t.integer "prep_minutes"
    t.text "ingredients", null: false
    t.text "steps", null: false
    t.string "nutrient_focus"
    t.string "emoji", default: "🥣"
    t.boolean "published", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "consultation_id"
    t.integer "rating", null: false
    t.text "comment"
    t.boolean "approved", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultation_id"], name: "index_reviews_on_consultation_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.string "key", null: false
    t.text "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_settings_on_key", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name", null: false
    t.string "phone"
    t.string "role", default: "parent", null: false
    t.string "locale", default: "en", null: false
    t.string "city"
    t.string "relation"
    t.boolean "active", default: true, null: false
    t.datetime "consent_at"
    t.datetime "deletion_requested_at"
    t.datetime "anonymized_at"
    t.datetime "last_seen_at"
    t.string "provider"
    t.string "uid"
    t.string "referral_code"
    t.bigint "referred_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true, where: "(email IS NOT NULL)"
    t.index ["phone"], name: "index_users_on_phone", unique: true, where: "(phone IS NOT NULL)"
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
    t.index ["referral_code"], name: "index_users_on_referral_code", unique: true
    t.index ["referred_by_id"], name: "index_users_on_referred_by_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "vaccinations", force: :cascade do |t|
    t.bigint "child_id", null: false
    t.string "name", null: false
    t.date "due_on", null: false
    t.date "given_on"
    t.string "notes"
    t.datetime "reminded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_id"], name: "index_vaccinations_on_child_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "appointments", "children"
  add_foreign_key "appointments", "consultations"
  add_foreign_key "appointments", "users"
  add_foreign_key "articles", "categories"
  add_foreign_key "bookmarks", "articles"
  add_foreign_key "bookmarks", "users"
  add_foreign_key "child_logs", "children"
  add_foreign_key "child_milestones", "children"
  add_foreign_key "child_milestones", "milestones"
  add_foreign_key "children", "users"
  add_foreign_key "comments", "posts"
  add_foreign_key "comments", "users"
  add_foreign_key "consultations", "children"
  add_foreign_key "consultations", "packages"
  add_foreign_key "consultations", "payments"
  add_foreign_key "consultations", "users"
  add_foreign_key "coupons", "users", column: "owner_id"
  add_foreign_key "device_tokens", "users"
  add_foreign_key "growth_records", "children"
  add_foreign_key "messages", "consultations"
  add_foreign_key "messages", "users", column: "sender_id"
  add_foreign_key "notifications", "users"
  add_foreign_key "payments", "children"
  add_foreign_key "payments", "coupons"
  add_foreign_key "payments", "packages"
  add_foreign_key "payments", "users"
  add_foreign_key "posts", "users"
  add_foreign_key "quiz_attempts", "quizzes"
  add_foreign_key "quiz_attempts", "users"
  add_foreign_key "reviews", "consultations"
  add_foreign_key "reviews", "users"
  add_foreign_key "users", "users", column: "referred_by_id"
  add_foreign_key "vaccinations", "children"
end
