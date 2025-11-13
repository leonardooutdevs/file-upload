# frozen_string_literal: true

module Uploads
  module Broadcasts
    # Broadcast Turbo Stream updates for Upload changes
    class Update
      def self.call(...) = new(...).call

      def initialize(upload)
        @upload = upload
      end

      def call
        _broadcast_status
        _broadcast_info_stats
        _broadcast_products_header

        _broadcast_errors if upload.saved_change_to_error_logs?

        return unless upload.completed?

        _broadcast_complete_update
      end

      private

      attr_reader :upload

      def _broadcast_status
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'upload-status-badge',
          partial: 'uploads/status_badge',
          locals: { upload: }
        )
      end

      def _broadcast_errors
        if upload.error_logs.any?
          Turbo::StreamsChannel.broadcast_replace_to(
            "upload_#{upload.id}",
            target: 'errors-section',
            partial: 'uploads/errors_section',
            locals: { upload: }
          )
        else
          Turbo::StreamsChannel.broadcast_replace_to(
            "upload_#{upload.id}",
            target: 'errors-section',
            html: ''
          )
        end
      end

      def _broadcast_complete_update
        _broadcast_errors
        _broadcast_currency_snapshots
        _broadcast_products_section
      end

      def _broadcast_info_stats
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'upload-info-stats',
          partial: 'uploads/info_stats',
          locals: { upload: }
        )
      end

      def _broadcast_currency_snapshots
        return unless upload.currency_snapshots.any?

        _broadcast_currency_snapshots_section
      end

      def _broadcast_currency_snapshots_section
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'currency-snapshots-section',
          partial: 'uploads/currency_snapshots_section',
          locals: { upload: }
        )
      end

      def _broadcast_products_section
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'products-section',
          partial: 'uploads/products_section',
          locals: { upload: }
        )
      end

      def _broadcast_products_header
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'products-header',
          partial: 'uploads/products_header',
          locals: { count: upload.products.count }
        )
      end

      def _remove_products_loading_skeletons
        Turbo::StreamsChannel.broadcast_remove_to(
          "upload_#{upload.id}",
          target: 'products-skeleton-mobile'
        )

        Turbo::StreamsChannel.broadcast_remove_to(
          "upload_#{upload.id}",
          target: 'products-skeleton-desktop'
        )
      end
    end
  end
end
