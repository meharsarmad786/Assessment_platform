Rails.application.routes.draw do
  get 'self_assessment/show'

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
  get '/results', to: 'results#show'
end
