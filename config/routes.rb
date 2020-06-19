Rails.application.routes.draw do
  devise_for :users, controllers: {
    confirmations: 'confirmations',
    registrations: 'registrations'
  }
  root to: 'dashboard#show'
end
