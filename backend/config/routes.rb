Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
      post "auth/session", to: "auth/sessions#create"
      delete "auth/session", to: "auth/sessions#destroy"
      get "dashboard", to: "dashboard#show"
      resources :products
    end
  end
end
