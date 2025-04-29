Rails.application.routes.draw do
  # Authentication routes
  get 'auth/:provider/callback', to: 'sessions#create'
  get 'auth/failure', to: 'sessions#failure'
  get 'signout', to: 'sessions#destroy', as: 'signout'

  get "chat_threads/index"
  get "chat_threads/show"
  get "chat_threads/create"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Root path goes to Home controller
  root 'home#index'

  # Chat and Messages
  resources :chats do
    resources :messages, only: [:create] do
      collection do
        post :stream
      end
    end
  end

  # Legacy chat routes (can be removed once migration is complete)
  get "chat", to: "chats#show"
  post "chat/ask", to: "chats#ask"
  post "chat_stream", to: "chats#ask_stream"
end
