Rails.application.routes.draw do
  get 'self_assessment/show'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
  root to: 'dashboard#show'
end
