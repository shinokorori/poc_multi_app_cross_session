Rails.application.routes.draw do
  devise_for :users
  root "home#index"

  namespace :api do
    namespace :v1 do
      resource :profile, only: [:show], controller: "profile"
    end
  end
end
