Rails.application.routes.draw do
  root "sessions#new"
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :events, only: [ :index ] do
    collection do
      post :sync
    end
    member do
      post :upvote
      post :downvote
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end