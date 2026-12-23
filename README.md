# LittleSteps — Parenting & Baby Care platform

A mobile-first Rails 8 application where parents learn age-wise parenting, food, health and development guidance, track their children, **buy a consultation package (Razorpay)** and **chat privately in real time with the expert/admin**. A full admin console manages users, chats, payments, content and settings.

> **Medical safety:** the app never diagnoses and never gives medicine names or doses. Health guides follow a fixed 6-section format with emergency warning signs; disclaimers appear throughout. Have a paediatrician review all seeded content and the privacy/terms text (they are drafts) before launch.

## Stack
Ruby 3.4 · Rails 8.1 · PostgreSQL · Hotwire (Turbo Streams + Stimulus, importmap — no Node build) · ActionCable · Active Storage · Devise · Rack::Attack · Razorpay REST API · Firebase Cloud Messaging (optional). Hand-written responsive CSS (teal/mint, peach, lavender, cream).

## Run locally
```bash
bundle install
export DB_HOST=/var/run/postgresql DB_USER=$USER   # or set DB_PASSWORD / use DATABASE_URL
bin/rails db:create db:migrate db:seed
bin/rails s
```
* Parents: http://localhost:3000 — sign up with mobile number or email.
* Admin: http://localhost:3000/admin/login. In **development** the seed creates `admin@littlesteps.test` / `admin-password-123`. In **production** set `ADMIN_EMAIL`, `ADMIN_PASSWORD` (and optionally `ADMIN_NAME`) before `db:seed`; no default admin is ever created.
* Tests: `bundle exec rspec` (53 examples: payment verification, webhooks, chat access, uploads, permissions, data erasure…).

## Credentials & integrations — where to add them
Nothing is faked. Without keys, paid checkout is disabled with a clear message; nothing is unlocked.

| Feature | Environment variables | Notes |
|---|---|---|
| **Razorpay** (UPI, cards, netbanking) | `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET` | Dashboard → Webhooks → URL `https://<host>/webhooks/razorpay`, events `payment.captured`, `payment.failed`, `order.paid`, `refund.processed`. Use test keys first. |
| Google login | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | Redirect URI `https://<host>/users/auth/google_oauth2/callback`. Buttons appear automatically when set. |
| Push (FCM) | `FCM_SERVICE_ACCOUNT_JSON` (JSON contents), `FIREBASE_WEB_CONFIG` (web app config JSON), `FIREBASE_VAPID_KEY` | Parents enable it from Profile. In-app live notifications work without it. |
| Email (password reset) | `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `MAIL_FROM`, `APP_HOST` | |
| File storage | `ACTIVE_STORAGE_SERVICE=amazon`, `S3_BUCKET`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_REGION`, `S3_ENDPOINT` (for S3-compatible) | Default is local disk — use S3/R2 in production. |
| Encryption of medical history | `AR_ENCRYPTION_PRIMARY_KEY`, `AR_ENCRYPTION_DETERMINISTIC_KEY`, `AR_ENCRYPTION_KEY_DERIVATION_SALT` | Generate with `bin/rails db:encryption:init`. **Back these up** — data is unreadable without them. |
| Core | `SECRET_KEY_BASE`, `APP_HOST`, `DATABASE_URL` (or `DB_*`) | |

## Scheduled jobs (cron / your platform's scheduler)
```
0 7 * * *  cd app && bin/rails reminders:daily          # vaccination, daily tip, milestone, follow-up, expiry, doctor-visit notifications
30 3 * * * cd app && bin/rails storage:purge_unattached # tidy rejected uploads
0 2 * * *  cd app && bin/backup_db /var/backups/littlesteps
```

## What's inside
**Parent app (bottom nav: Home · Explore · My Child · Chat · Profile; sidebar on desktop)**
* Registration (mobile/email/Google), consent capture, referral codes, Hindi/English switch.
* Home: personalised by child age — daily tip, food idea, care tip, activity, expert advice, reminders, categories, recipes, recommended articles/videos, trending, consultation card.
* Explore: 18 categories across all 7 groups (baby care, food, health, behaviour, growth, parenting, special guidance) with ~90 seeded guides, 14 recipes, quizzes, FAQs, library by type (article/video/infographic/PDF/course/food chart/health guide), search, bookmarks, share, moderated community.
* My Child: multiple children, auto age/age-group, growth charts, vaccination reminders (editable), milestone tracker + calendar, food/sleep/activity/doctor logs, weekly plan (food · sleep · activity), printable report, appointment booking.
* Paid consultation: packages → checkout (coupon/referral) → Razorpay → **server-side signature verification** → chat unlocks, validity countdown, invoice, payment history, ratings.
* Chat: real-time text, images, documents, voice notes, read receipts, typing + online presence, unread badges, search, close consultation. Files are served only to the two participants via short-lived links.

**Admin console (`/admin`)** — dashboard (users, active, children, consultations, pending, revenue…), parents (block/reactivate, erase on deletion request), child profiles, chat inbox with child context, payments + refunds (Razorpay), subscriptions, packages/pricing, coupons, categories, articles/videos/guides (cover + file uploads), recipes, daily tips, milestones, FAQs, broadcast notifications, reviews moderation, community moderation, appointments, reports, settings (expert name, invoice details, disclaimer).

## Data model (PostgreSQL)
`users` (role parent|admin) → `children` → `growth_records`, `vaccinations`, `child_logs`, `child_milestones`→`milestones`
`packages` → `payments` (Razorpay order/payment ids, invoice, refund) → `consultations` (user, child, package, validity, status) → `messages` (+ Active Storage file)
`categories` → `articles`; `recipes`, `daily_tips`, `faqs`, `quizzes`/`quiz_attempts`, `bookmarks`
`notifications`, `device_tokens`, `reviews`, `coupons`, `appointments`, `posts`/`comments`, `settings`

## Security & privacy
* Role-based access (`Admin::BaseController`), every parent query scoped to `current_user`; cross-user access returns 404 (covered by specs).
* Payments: order created server-side; amount never taken from the client; HMAC-SHA256 verified with constant-time compare; webhook signature + amount check; activation is idempotent.
* Uploads: type allow-lists verified against the real file content (not just the declared type), size limits, no public URLs for chat files.
* Medical history encrypted (Active Record Encryption); passwords hashed (bcrypt); login/sign-up/reset throttled (Rack::Attack); Devise paranoid mode; CSRF everywhere; admins cannot be created via sign-up.
* DPDP-aligned: consent at sign-up, delete a child any time, request full erasure → admin erases personal & child data, payment rows kept anonymised.
* **Backups & recovery:** `bin/backup_db` (custom-format `pg_dump`, 14-day retention; restore command inside). Also back up the file storage bucket and the three encryption keys; test a restore regularly.

## Known gaps — please read
* Razorpay/FCM/Google/SMTP code paths are implemented to the vendors' documented APIs and the signature logic is unit-tested, but **have not been exercised against live vendor accounts** (no keys here). Run one test-mode payment end-to-end before launch.
* Mobile OTP login/SMS isn't included (needs an SMS provider); mobile numbers work as login with a password.
* Video consultation is stored as an appointment request only (no video provider connected).
* Hindi: UI, categories, daily-tip subset and some titles are translated; most long article bodies are English-only (admin can add Hindi per article).
* Videos, infographics and PDFs are managed in admin but none are pre-seeded; add real ones there.
* Growth charts plot the child's own trend; WHO percentile curves are not included.
* Vaccination list is a general India schedule — confirm with the paediatrician (the app says so).
* Privacy Policy / Terms are drafts for legal review. Child photos use signed, unguessable Active Storage URLs (not login-gated); chat files are login-gated.
* Background jobs use Rails' in-process async adapter; switch to Solid Queue/Sidekiq for heavy scale. ActionCable uses the Postgres adapter in production (no Redis needed).
