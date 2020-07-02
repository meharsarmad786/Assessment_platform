Rails.application.routes.draw do
  resources :self_assessments, only: [:new, :create] do
    resources :sections, only: [:show], param: :number, module: 'representatives'
    resources :answers, only: [:create], module: 'representatives'
  end

  resources :results, only: [:index], module: 'representatives'

  resources :employee_assessments, only: :create do
    resources :sections, only: [:show], param: :number, module: 'employees'
    resources :answers, only: [:create], module: 'employees'
  end

  resources :assessments, only: [:new, :create] do
    member do
      get :final_check
    end
  end

  devise_for :users, controllers: {
    confirmations: 'confirmations',
    registrations: 'registrations'
  }

  devise_scope :user do
    # Interstitial page for after a user signs up, but before they've confirmed
    # their email.
    get '/confirm_email', to: 'devise/registrations#awaiting_confirmation'
  end

  root to: 'dashboard#show'
end
