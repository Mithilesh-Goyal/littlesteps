Rails.application.routes.draw do
  controllers = { passwords: "users/passwords" }
  controllers[:omniauth_callbacks] = "users/omniauth_callbacks" if ENV["GOOGLE_CLIENT_ID"].present?
  devise_for :users, skip: [ :sessions, :registrations ], controllers: controllers
  devise_scope :user do
    get    "login",  to: "users/sessions#new", as: :new_user_session
    post   "login",  to: "users/sessions#create", as: :user_session
    delete "logout", to: "users/sessions#destroy", as: :destroy_user_session
    get    "admin/login", to: "users/sessions#new", defaults: { portal: "admin" }, as: :admin_login
    get    "signup", to: "users/registrations#new", as: :new_user_registration
    post   "signup", to: "users/registrations#create", as: :user_registration
  end

  root "home#index"

  # Public pages
  get "privacy", to: "pages#privacy"
  get "terms", to: "pages#terms"
  get "disclaimer", to: "pages#disclaimer"
  get "emergency", to: "pages#emergency"
  get "faqs", to: "faqs#index"
  get "up" => "rails/health#show", as: :rails_health_check
  get "firebase-messaging-sw.js", to: "device_tokens#service_worker"

  # Parent app
  get "explore", to: "explore#index"
  get "explore/:slug", to: "explore#show", as: :explore_category
  get "library", to: "library#index"
  get "search", to: "search#index"
  resources :articles, only: :show, param: :slug do
    resource :bookmark, only: [ :create, :destroy ]
  end
  resources :bookmarks, only: :index
  resources :recipes, only: [ :index, :show ]
  resources :quizzes, only: [ :index, :show ] do
    post :submit, on: :member
  end
  resources :posts, path: "community", only: [ :index, :show, :new, :create ] do
    resources :comments, only: :create
  end
  resources :appointments, only: [ :index, :new, :create ] do
    patch :cancel, on: :member
  end

  resources :children, path: "child" do
    member do
      post :select
      get :plans
      get :report
    end
    resources :growth_records, path: "growth", only: [ :index, :create, :destroy ]
    resources :vaccinations, only: [ :index, :update, :create ]
    resources :logs, controller: "child_logs", only: [ :index, :create, :destroy ]
    resources :milestones, controller: "child_milestones", only: [ :index, :create, :destroy ]
  end

  resources :packages, only: :index
  resource :checkout, only: [ :new, :create ] do
    post :verify
    post :failed
  end
  resources :payments, only: [ :index, :show ]
  post "webhooks/razorpay", to: "webhooks#razorpay"
  # Called by an external scheduler (see README "Scheduled jobs"); protected by CRON_TOKEN.
  post "internal/cron/:task", to: "internal/cron#run", as: :internal_cron

  resources :chats, only: [ :index, :show ] do
    member do
      post :close
      post :read
    end
  end
  resources :consultations, only: [] do
    resources :messages, only: :create
    resources :reviews, only: :create
  end
  get "messages/:id/file", to: "messages#file", as: :message_file

  resources :notifications, only: :index do
    post :read_all, on: :collection
    post :read, on: :member
  end
  resources :device_tokens, only: :create

  resource :profile, only: [ :show, :edit, :update ] do
    post :request_deletion
    delete :cancel_deletion
  end
  patch "locale/:locale", to: "locales#update", as: :locale

  # Admin
  namespace :admin do
    root "dashboard#index"
    resources :users, only: [ :index, :show ] do
      member do
        patch :block
        patch :unblock
        post :process_deletion
      end
    end
    resources :children, only: [ :index, :show ]
    resources :chats, only: [ :index, :show ] do
      member do
        post :close
        post :read
      end
    end
    resources :payments, only: [ :index, :show ] do
      post :refund, on: :member
    end
    resources :consultations, path: "subscriptions", only: [ :index ] do
      post :close, on: :member
    end
    resources :packages, except: :show
    resources :coupons, except: :show
    resources :categories, except: :show
    resources :articles, except: :show
    resources :recipes, except: :show
    resources :daily_tips, path: "tips", except: :show
    resources :faqs, except: :show
    resources :milestones, except: :show
    resources :notifications, only: [ :index, :new, :create ]
    resources :reviews, only: [ :index, :update, :destroy ]
    resources :posts, path: "community", only: [ :index, :update, :destroy ]
    resources :appointments, only: [ :index, :update ]
    get "reports", to: "reports#index"
    resource :settings, only: [ :show, :update ]
  end
end
