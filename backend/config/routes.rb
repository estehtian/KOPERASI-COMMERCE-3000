Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
      get "dashboard", to: "dashboard#show"
      resources :products
    end
  end
end
