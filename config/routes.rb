# frozen_string_literal: true

Rails.application.routes.draw do
  # Health check endpoint
  get 'up' => 'rails/health#show', as: :rails_health_check

  # API v1 routes
  namespace :api do
    namespace :v1 do
      resources :uploads, only: %i[create show]
      resources :products, only: [:index]
    end
  end
end
