Rails.application.routes.draw do
  root "home#index"
  get "api_demo", to: "api_demo#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
