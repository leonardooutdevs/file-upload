# frozen_string_literal: true

module Api
  module V1
    # Base controller for API v1 endpoints with common functionality
    class BaseController < ApplicationController
      skip_before_action :verify_authenticity_token
      skip_before_action :allow_browser, raise: false

      rescue_from ActiveRecord::RecordNotFound, with: :_not_found
      rescue_from ActionController::ParameterMissing, with: :_bad_request

      private

      def _search_params
        params.fetch(:q, {}).with_defaults(s: 'id desc')
      end

      def _not_found
        render json: { error: 'Resource not found' }, status: :not_found
      end

      def _bad_request(exception)
        render json: { error: exception.message }, status: :bad_request
      end
    end
  end
end
