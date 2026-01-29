Rails.application.routes.draw do
  # Marketing / Landing Page
  root "pages#home"

  # Dashboard (authenticated)
  get "dashboard", to: "dashboard#show", as: :dashboard

  # Authentication
  resource :session
  resource :registration, only: [:new, :create]
  resources :passwords, param: :token

  # Scheduling
  resources :service_types
  resources :appointments do
    member do
      post :confirm
      post :start
      post :complete
      post :cancel
    end
    resource :clinical_note, only: [:show, :new, :create, :edit, :update] do
      post :finalize
    end
  end

  # Clients
  resources :clients do
    resources :consents, only: [:index, :new, :create]
  end

  # Clinical Notes amendments
  resources :clinical_notes, only: [] do
    resources :note_amendments, only: [:new, :create]
  end

  # Billing
  resources :invoices do
    member do
      post :finalize_invoice
      post :void_invoice
    end
  end

  # Webhooks
  namespace :webhooks do
    post "stripe", to: "stripe#create"
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
