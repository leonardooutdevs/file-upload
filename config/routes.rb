# frozen_string_literal: true

require 'sidekiq/web'

Rails.application.routes.draw do
  mount Rswag::Api::Engine => '/swagger'
  mount Rswag::Ui::Engine => '/swagger'
  # Health check endpoint
  get 'up' => 'rails/health#show', as: :rails_health_check

  # Sidekiq Web UI (development only)
  mount Sidekiq::Web => '/sidekiq' if Rails.env.development?

  # Web routes (HTML views)
  root 'uploads#new'
  resources :uploads, only: %i[new create show]
  resources :products, only: [:index]

  # API v1 routes
  namespace :api do
    namespace :v1 do
      resources :uploads, only: %i[create show]
      resources :products, only: [:index]
    end
  end
end
