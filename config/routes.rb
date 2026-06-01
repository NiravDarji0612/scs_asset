require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions", registrations: "users/registrations" }

  authenticate :user, ->(u) { u.admin? } do
    mount Sidekiq::Web => "/sidekiq"
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root to: "dashboard#index"
  get "dashboard", to: "dashboard#index", as: :dashboard

  resources :employees do
    member do
      patch :deactivate
      patch :activate
    end
  end

  resources :departments

  resources :projects do
    member do
      get :board
      get :burndown
    end
    resources :tasks, shallow: true do
      member { patch :move }
      resources :comments, only: %i[create destroy], controller: "task_comments"
      resources :work_sessions, only: %i[index create update destroy]
    end
  end

  resources :attendances do
    collection do
      post :check_in
      post :check_out
      get :report
    end
  end

  resources :leave_requests do
    member do
      patch :approve
      patch :reject
    end
  end

  resources :leave_types
  resources :leave_balances, only: %i[index update]
  resources :holidays
  resources :timesheets do
    member do
      patch :approve
      patch :reject
    end
  end

  resources :notifications, only: %i[index show destroy] do
    collection { post :mark_all_read }
    member { post :mark_read }
  end

  resources :audits, only: %i[index show]

  get "search", to: "search#index", as: :search

  namespace :api do
    namespace :v1 do
      post   "auth/login",  to: "auth#login"
      delete "auth/logout", to: "auth#logout"

      resources :employees, only: %i[index show]
      resources :projects, only: %i[index show] do
        resources :tasks, only: %i[index show create update destroy], shallow: true do
          member { patch :move }
        end
      end
      resources :attendances, only: %i[index create]
      resources :leave_requests, only: %i[index create show]
      resources :timesheets, only: %i[index create]
      resources :notifications, only: %i[index]
    end
  end
end
