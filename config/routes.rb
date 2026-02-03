Rails.application.routes.draw do
  # Marketing / Landing Page
  root "pages#home"

  # Dashboard (authenticated)
  get "dashboard", to: "dashboard#show", as: :dashboard

  # Authentication
  resource :session
  resource :registration, only: [:new, :create]
  resources :passwords, param: :token

  # Onboarding wizard
  resource :onboarding, only: [:show], controller: "onboarding" do
    get :welcome
    get :practitioner_profile
    patch :practitioner_profile, action: :update_practitioner_profile
    get :practice_details
    patch :practice_details, action: :update_practice_details
    get :compliance_profile
    patch :compliance_profile, action: :update_compliance_profile
    get :services_review
    patch :services_review, action: :update_services_review
    post :skip_services_review
    get :first_patient
    post :first_patient, action: :create_first_patient
    post :skip_first_patient
    get :complete
  end

  # Settings
  resource :settings, only: [:show, :update]
  resources :availability_blocks, except: [:show]

  # Scheduling
  resources :service_types
  resources :appointments do
    member do
      post :confirm
      post :start
      post :complete
      post :cancel
      post :approve
      post :reject
    end
    collection do
      get :pending_approval
    end
    resource :clinical_note, only: [:show, :new, :create, :edit, :update] do
      post :finalize
    end
  end

  # Patients
  resources :patients do
    resources :consents, only: [:index, :new, :create]
    resources :booking_tokens, only: [:create, :destroy]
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

  # Public booking and payment portal (no auth required)
  scope module: :public, as: :public do
    get "book/:token", to: "bookings#show", as: :booking
    get "book/:token/availability", to: "bookings#availability", as: :booking_availability
    get "book/:token/confirm", to: "bookings#confirm", as: :booking_confirm
    post "book/:token", to: "bookings#create"
    get "book/:token/confirmation/:appointment_id", to: "bookings#confirmation", as: :booking_confirmation

    get "pay/:token/invoice/:invoice_id", to: "payments#show", as: :payment
    post "pay/:token/invoice/:invoice_id", to: "payments#create"
    get "pay/:token/invoice/:invoice_id/success", to: "payments#success", as: :payment_success
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
