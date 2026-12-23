class CreateCore < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email
      t.string :encrypted_password, null: false, default: ""
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at
      t.string :name, null: false
      t.string :phone
      t.string :role, null: false, default: "parent"
      t.string :locale, null: false, default: "en"
      t.string :city
      t.string :relation
      t.boolean :active, null: false, default: true
      t.datetime :consent_at
      t.datetime :deletion_requested_at
      t.datetime :anonymized_at
      t.datetime :last_seen_at
      t.string :provider
      t.string :uid
      t.string :referral_code
      t.references :referred_by, foreign_key: { to_table: :users }
      t.timestamps
    end
    add_index :users, :email, unique: true, where: "email IS NOT NULL"
    add_index :users, :phone, unique: true, where: "phone IS NOT NULL"
    add_index :users, :reset_password_token, unique: true
    add_index :users, :referral_code, unique: true
    add_index :users, [ :provider, :uid ], unique: true

    create_table :children do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.date :date_of_birth, null: false
      t.string :gender, null: false
      t.decimal :birth_weight_kg, precision: 5, scale: 2
      t.decimal :birth_height_cm, precision: 5, scale: 1
      t.text :birth_details
      t.text :feeding_habits
      t.text :sleep_routine
      t.text :allergies
      t.text :medical_history # encrypted at model level
      t.timestamps
    end

    create_table :growth_records do |t|
      t.references :child, null: false, foreign_key: true
      t.date :measured_on, null: false
      t.decimal :weight_kg, precision: 5, scale: 2
      t.decimal :height_cm, precision: 5, scale: 1
      t.decimal :head_cm, precision: 5, scale: 1
      t.timestamps
    end

    create_table :vaccinations do |t|
      t.references :child, null: false, foreign_key: true
      t.string :name, null: false
      t.date :due_on, null: false
      t.date :given_on
      t.string :notes
      t.datetime :reminded_at
      t.timestamps
    end

    create_table :child_logs do |t|
      t.references :child, null: false, foreign_key: true
      t.string :kind, null: false # food, sleep, activity, doctor
      t.datetime :logged_at, null: false
      t.string :title, null: false
      t.integer :minutes
      t.text :notes
      t.timestamps
    end
    add_index :child_logs, [ :child_id, :kind, :logged_at ]

    create_table :milestones do |t|
      t.string :area, null: false # motor, speech, cognitive, social
      t.integer :age_months, null: false
      t.string :title_en, null: false
      t.string :title_hi
      t.timestamps
    end

    create_table :child_milestones do |t|
      t.references :child, null: false, foreign_key: true
      t.references :milestone, null: false, foreign_key: true
      t.date :achieved_on, null: false
      t.timestamps
    end
    add_index :child_milestones, [ :child_id, :milestone_id ], unique: true

    create_table :categories do |t|
      t.string :slug, null: false
      t.string :group_key, null: false # baby_care, food, health, behaviour, growth, parenting, special
      t.string :name_en, null: false
      t.string :name_hi
      t.string :icon, default: "🍼"
      t.integer :position, default: 0
      t.timestamps
    end
    add_index :categories, :slug, unique: true

    create_table :articles do |t|
      t.references :category, foreign_key: true
      t.string :kind, null: false, default: "article" # article video infographic pdf course food_chart health_guide
      t.string :slug, null: false
      t.string :title_en, null: false
      t.string :title_hi
      t.text :summary_en
      t.text :summary_hi
      t.text :body_en
      t.text :body_hi
      t.string :video_url
      t.integer :min_month, null: false, default: 0
      t.integer :max_month, null: false, default: 144
      t.boolean :published, null: false, default: false
      t.boolean :featured, null: false, default: false
      t.integer :views_count, null: false, default: 0
      t.datetime :published_at
      t.timestamps
    end
    add_index :articles, :slug, unique: true
    add_index :articles, [ :published, :kind ]

    create_table :recipes do |t|
      t.string :title_en, null: false
      t.string :title_hi
      t.string :meal, null: false # breakfast lunch dinner snack puree
      t.integer :min_month, null: false, default: 6
      t.integer :max_month, null: false, default: 60
      t.integer :prep_minutes
      t.text :ingredients, null: false
      t.text :steps, null: false
      t.string :nutrient_focus # iron, calcium, protein, vitamins
      t.string :emoji, default: "🥣"
      t.boolean :published, null: false, default: true
      t.timestamps
    end

    create_table :daily_tips do |t|
      t.string :kind, null: false # tip, food, care, activity, expert
      t.integer :min_month, null: false, default: 0
      t.integer :max_month, null: false, default: 144
      t.text :text_en, null: false
      t.text :text_hi
      t.boolean :active, null: false, default: true
      t.timestamps
    end

    create_table :faqs do |t|
      t.string :question_en, null: false
      t.string :question_hi
      t.text :answer_en, null: false
      t.text :answer_hi
      t.integer :position, default: 0
      t.boolean :published, null: false, default: true
      t.timestamps
    end

    create_table :bookmarks do |t|
      t.references :user, null: false, foreign_key: true
      t.references :article, null: false, foreign_key: true
      t.timestamps
    end
    add_index :bookmarks, [ :user_id, :article_id ], unique: true

    create_table :packages do |t|
      t.string :name, null: false
      t.text :description
      t.integer :price_paise, null: false
      t.integer :validity_days, null: false, default: 7
      t.text :features
      t.boolean :active, null: false, default: true
      t.boolean :highlighted, null: false, default: false
      t.integer :position, default: 0
      t.timestamps
    end

    create_table :coupons do |t|
      t.string :code, null: false
      t.integer :percent_off, null: false
      t.integer :max_uses
      t.integer :uses_count, null: false, default: 0
      t.datetime :expires_at
      t.boolean :active, null: false, default: true
      t.references :owner, foreign_key: { to_table: :users } # referral coupons belong to one user
      t.timestamps
    end
    add_index :coupons, :code, unique: true

    create_table :payments do |t|
      t.references :user, foreign_key: true
      t.references :package, null: false, foreign_key: true
      t.references :child, foreign_key: true
      t.references :coupon, foreign_key: true
      t.integer :amount_paise, null: false
      t.integer :discount_paise, null: false, default: 0
      t.string :status, null: false, default: "created" # created paid failed refunded
      t.string :razorpay_order_id
      t.string :razorpay_payment_id
      t.string :razorpay_refund_id
      t.string :method
      t.string :invoice_number
      t.string :buyer_name
      t.string :buyer_email
      t.string :buyer_phone
      t.string :failure_reason
      t.datetime :paid_at
      t.datetime :refunded_at
      t.integer :refunded_paise
      t.string :refund_reason
      t.timestamps
    end
    add_index :payments, :razorpay_order_id, unique: true
    add_index :payments, :razorpay_payment_id, unique: true
    add_index :payments, :invoice_number, unique: true

    create_table :consultations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :child, foreign_key: true
      t.references :package, null: false, foreign_key: true
      t.references :payment, null: false, foreign_key: true, index: { unique: true }
      t.string :status, null: false, default: "active" # active closed expired
      t.string :topic
      t.datetime :starts_at, null: false
      t.datetime :expires_at, null: false
      t.datetime :closed_at
      t.datetime :last_message_at
      t.datetime :expiry_reminded_at
      t.timestamps
    end

    create_table :messages do |t|
      t.references :consultation, null: false, foreign_key: true
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.string :kind, null: false, default: "text" # text image document voice system
      t.text :body
      t.datetime :read_at
      t.timestamps
    end
    add_index :messages, [ :consultation_id, :created_at ]

    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.string :kind, null: false, default: "general"
      t.string :title, null: false
      t.text :body
      t.string :url
      t.datetime :read_at
      t.timestamps
    end
    add_index :notifications, [ :user_id, :read_at ]

    create_table :device_tokens do |t|
      t.references :user, null: false, foreign_key: true
      t.string :token, null: false
      t.string :platform
      t.timestamps
    end
    add_index :device_tokens, :token, unique: true

    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :consultation, foreign_key: true
      t.integer :rating, null: false
      t.text :comment
      t.boolean :approved, null: false, default: false
      t.timestamps
    end

    create_table :posts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body, null: false
      t.string :status, null: false, default: "pending" # pending approved hidden
      t.timestamps
    end

    create_table :comments do |t|
      t.references :post, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body, null: false
      t.string :status, null: false, default: "approved"
      t.timestamps
    end

    create_table :appointments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :child, foreign_key: true
      t.references :consultation, foreign_key: true
      t.datetime :scheduled_at, null: false
      t.string :mode, null: false, default: "chat" # chat, video (future)
      t.text :notes
      t.string :status, null: false, default: "requested" # requested confirmed completed cancelled
      t.timestamps
    end

    create_table :quizzes do |t|
      t.string :title_en, null: false
      t.string :title_hi
      t.integer :min_month, default: 0
      t.integer :max_month, default: 144
      t.jsonb :questions, null: false, default: []
      t.boolean :published, null: false, default: true
      t.timestamps
    end

    create_table :quiz_attempts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :quiz, null: false, foreign_key: true
      t.integer :score, null: false
      t.integer :total, null: false
      t.timestamps
    end

    create_table :settings do |t|
      t.string :key, null: false
      t.text :value
      t.timestamps
    end
    add_index :settings, :key, unique: true
  end
end
