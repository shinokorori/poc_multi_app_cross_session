Rails.application.routes.draw do
  root "home#index"
  get "api_demo", to: "api_demo#index"

  namespace :api do
    resource :user, only: [] do
      get :info, on: :collection
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
