require 'sidekiq/web'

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

  resources :staff_surveys, only: [:new, :create, :edit, :update] do
    collection do
      get 'start', action: 'landing_page', as: 'landing_page'
    end

    resources :sections, only: [:show], param: :number, module: 'staff_surveys'
    resources :answers, only: [:create], module: 'staff_surveys'
  end

  resources :organisations, only: [:edit, :update] do
    post :data_request, on: :member
    post :student_survey_request, on: :member
    get '/student_surveys/start', to: 'student_surveys#new'
  end

  resources :student_surveys, only: [:create]

  resources :viewers, only: [:index] do
    post :bulk_update, on: :collection
  end

  resources :permitted_domains, only: [:index] do
    collection do
      post :update_all
    end
  end

  resources :assessments, only: [:edit, :update, :show] do
    member do
      get  'start'
      post 'launch'
      post 'launch_staff_surveys'
      post 'launch_student_surveys'
      post 'close_staff_surveys'
      post 'close_student_surveys'
      get  'mark_information'
      %w[gold silver official_member bronze].each do |asset|
        get asset, to: "downloads##{asset}"
      end
    end
    resources :representatives, only: [:new, :create], module: 'assessments'
    resources :student_results, only: :index, module: 'assessments' do
      collection do
        namespace 'comparisons', module: 'survey_results/comparisons' do
          resources :sections, only: [:show]
          resources :questions, only: [:show] do
            get 'filter_demographics', to: 'questions#filter_demographics', as: :student_filter_demographics
          end
        end

        get 'comparisons', to: 'survey_results/comparisons/assessments#show', as: :student_comparison
        # We're pretty nastily nested here (Rails recommends no more than 3
        # deep). We could unpeel it into individual routes, if this gets
        # confusing.
        resources :sections, module: 'survey_results', only: [:show] do
          member do
            resource :bar, module: 'sections', only: :show, as: 'student_section_bar' do
              collection { get :preview }
            end
          end
        end

        resources :questions, module: 'survey_results', only: [:show] do
          get 'filter_demographics', to: 'questions#filter_demographics', as: :student_filter_demographics

          member do
            resource :bar, only: :show, module: 'questions', as: 'student_question_bar'
          end
        end
      end
    end

    resources :employee_results, only: :index, module: 'assessments' do
      collection do
        namespace 'comparisons', module: 'survey_results/comparisons' do
          resources :sections, only: [:show]
          resources :questions, only: [:show] do
            get 'filter_demographics', to: 'questions#filter_demographics', as: :filter_demographics
          end
        end

        get 'comparisons', to: 'survey_results/comparisons/assessments#show', as: :comparison
        # We're pretty nastily nested here (Rails recommends no more than 3
        # deep). We could unpeel it into individual routes, if this gets
        # confusing.
        resources :sections, module: 'survey_results', only: [:show] do
          member do
            resource :bar, module: 'sections', only: :show, as: 'section_bar' do
              collection { get :preview }
            end
          end
        end

        resources :questions, module: 'survey_results', only: [:show] do
          get 'filter_demographics', to: 'questions#filter_demographics', as: :filter_demographics

          member do
            resource :bar, only: :show, module: 'questions', as: 'question_bar'
          end
        end
      end
    end

    resources :self_assessment_results, only: :index, module: 'assessments'
  end

  resources :memberships, only: [:new, :create] do
    collection do
      post :calculate_staff_survey_cost
      post :calculate_staff_and_student_survey_cost
    end
  end

  get 'memberships/:organisation_id/renew', to: 'memberships#renew', as: :renew_membership
  post 'memberships/:organisation_id/renew_membership', to: 'memberships#renew_create', as: :create_renew_membership

  resources :locations, only: [:new, :edit] do
    collection do
      post :bulk_modify
    end
  end

  # E-learning resources
  resources :resources, only: [:index, :show]
  get 'category', to: 'resources#category'
  get '/library/:organisation_id', to: 'library_magic_links#new', as: :new_library_magic_link
  post '/library/:organisation_id', to: 'library_magic_links#create', as: :library_magic_links
  get '/employees/library_sign_in', to: 'employees/library_sessions#new'

  resources :action_plan_items, only: [:create, :update, :destroy]
  get 'action_plan', to: 'action_plan_items#index'

  resources :departments, only: [:new, :edit] do
    collection do
      post :bulk_modify
    end
  end

  resources :payments, only: :new do
    collection do
      post 'create_checkout_session'
      post 'success_webhook'
      get  'success'
    end
  end

  devise_for :users, controllers: {
    confirmations: 'confirmations',
    invitations: 'invitations',
    registrations: 'registrations',
    sessions: 'sessions',
    passwords: 'passwords'
  }

  # We're using devise for employees, but we don't use _any_ of their
  # controllers. So this doesn't actually create any routes right now, it just
  # tells Devise that Employee exists, which adds :employee as a Warden scope
  # so you can pass an instance of an employee to Devise methods like sign_in.
  devise_for :employees

  devise_scope :user do
    # Interstitial page for after a user signs up, but before they've confirmed
    # their email.
    get '/confirm_email', to: 'devise/registrations#awaiting_confirmation'
    get '/one_time_password', to: 'sessions#one_time_password'
    post '/one_time_password', to: 'sessions#sign_in_with_one_time_password'
  end

  resources :otp_secrets, only: [:new, :create]

  get '/admin', to: redirect('/admins/users')

  get '/god', to: redirect('/admins/users')

  devise_for :admins, controllers: {
    sessions: 'admins/sessions'
  }

  scope :admins do
    post '/users/:id/impersonate', to: 'admins/users#impersonate', as: :impersonate_user
    post '/users/:id/stop_impersonating', to: 'admins/users#stop_impersonating', as: :stop_impersonating_user
    patch '/active_surveys/update_all', to: 'admins/active_surveys#update_all', as: :update_active_surveys
    post '/assessments/:id/skip_payment', to: 'admins/assessments#skip_payment', as: :assessment_skip_payment
    delete '/users/:id/reset_2fa', to: 'admins/users#reset_2fa', as: :reset_2fa_for_user
    post '/user/:id/resend_self_assessment_invite', to: 'admins/users#resend_self_assessment_invite', as: :resend_self_assessment_invite
  end

  namespace :admins do
    resources :users, only: [:index, :edit, :update, :destroy]
    resources :organisations, only: [:index, :edit, :update]
    resources :otp_secrets, only: [:new, :create]
    resources :surveys, only: [:index, :new, :edit, :create, :update, :show] do
      resources :sections, except: [:show], module: 'surveys'
    end
    # Re-open a sections resource for nesting
    resources :sections, only: [] do
      scope module: :questions, except: [:index, :show, :destroy] do
        resources :progress_questions
        resources :tick_questions
        resources :likert_questions
      end
    end
    # Re-open a questions resource for nesting
    resources :questions, only: [] do
      resources :recommendations, except: [:show], module: 'questions'
    end
    resources :active_surveys, only: [:index]
    # Destroy is the same for all question types
    resources :questions, only: [:destroy]
    resources :countries, except: [:show]
  end

  devise_scope :admin do
    get '/admins/one_time_password', to: 'admins/sessions#one_time_password'
    post '/admins/one_time_password', to: 'admins/sessions#sign_in_with_one_time_password'
  end

  # Use Balrog for Sidekiq. This clashes _slightly_ with our staging/PR app
  # use of Balrog, they share the same password. There's not really a way
  # around this for the time being.
  Sidekiq::Web.use Balrog::RoutesMiddleware
  mount Sidekiq::Web => '/sidekiq'

  root to: 'dashboard#show'
end
