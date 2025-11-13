# frozen_string_literal: true

module Products
  module Broadcasts
    # Broadcast Turbo Stream updates when a new Product is created
    class Create
      def self.call(...) = new(...).call

      def initialize(product)
        @product = product
      end

      def call
        return unless product.upload.processing?

        _broadcast_product_to_mobile
        _broadcast_product_to_desktop
        _broadcast_products_count
      end

      private

      attr_reader :product

      def _broadcast_product_to_mobile
        Turbo::StreamsChannel.broadcast_prepend_to(
          "upload_#{product.upload_id}",
          target: 'products-list-mobile',
          partial: 'products/mobile_card',
          locals: { product: }
        )
      end

      def _broadcast_product_to_desktop
        Turbo::StreamsChannel.broadcast_prepend_to(
          "upload_#{product.upload_id}",
          target: 'products-table-body-desktop',
          partial: 'products/desktop_row',
          locals: { product: }
        )
      end

      def _broadcast_products_count
        count = product.upload.products.count
        Turbo::StreamsChannel.broadcast_update_to(
          "upload_#{product.upload_id}",
          target: 'products-count',
          partial: 'products/count',
          locals: { count: }
        )
      end
    end
  end
end
