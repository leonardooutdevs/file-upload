# frozen_string_literal: true

module Api
  module V1
    # Handles product listing with filters and sorting
    class ProductsController < BaseController
      def index
        @q = Product.ransack(_search_params)
        products = q.result(distinct: true)

        render json: ProductBlueprint.render_as_hash(products)
      end

      private

      attr_reader :q
    end
  end
end
