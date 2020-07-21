Rails.application.routes.draw do
  resources :self_assessments, only: [:new, :create] do
    resources :sections, only: [:show], param: :number, module: 'representatives'
    resources :answers, only: [:create], module: 'representatives'
  end

  get '/start/:organisation_id', to: 'magic_links#new', as: :new_magic_link
  post '/start/:organisation_id', to: 'magic_links#create', as: :magic_links
  get '/employees/sign_in', to: 'employees/sessions#new'

  # Thank you shown after an employee completes their assessment.
  get '/thank_you', to: 'thank_you#show'

  # This is a temporary route so Employers can launch assessments before we've
  # made the Assessment db table. TODO: Delete this route once we can actually
  # make an assessment record.
  post 'dashboard/launch_employee_assessments', to: 'dashboard#launch_employee_assessments'

  resources :employee_assessments, only: [:new, :create, :edit, :update] do
    collection do
      get 'start', action: 'landing_page', as: 'landing_page'
    end

    resources :sections, only: [:show], param: :number, module: 'employees'
    resources :answers, only: [:create], module: 'employees'
  end

  resources :organisations, only: [:edit, :update]

  resources :assessments, only: [:edit, :update, :show] do
    member do
      post 'launch'
      post 'close_self_assessment'
      post 'launch_employee_assessments'
      post 'close_employee_assessments'
    end
    resources :representatives, only: [:new, :create], module: 'assessments'
    resources :employee_results, only: :index, module: 'assessments'
    resources :self_assessment_results, only: :index, module: 'assessments'
  end

  resources :memberships, only: [:new, :create] do
    collection do
      post :calculate_cost
    end
  end
  resources :locations, only: [:new, :edit] do
    collection do
      post :bulk_modify
    end
  end

  # E-learning resources
  resources :resources, only: [:index, :show]

  resources :departments, only: [:new, :edit] do
    collection do
      post :bulk_modify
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
