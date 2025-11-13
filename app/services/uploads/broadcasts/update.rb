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
        _broadcast_status if upload.saved_change_to_status?
        _broadcast_processed_rows if upload.saved_change_to_processed_rows?
        _broadcast_errors if upload.saved_change_to_error_logs?

        return unless upload.completed?

        _broadcast_complete_update
      end

      private

      attr_reader :upload

      def _broadcast_processed_rows
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'processed-rows-value',
          partial: 'uploads/processed_rows_value',
          locals: { upload: }
        )
      end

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
        _broadcast_status
        _broadcast_info_stats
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

        _broadcast_currency_snapshots_header
      end

      def _broadcast_currency_snapshots_header
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'currency-snapshots-header',
          partial: 'uploads/currency_snapshots_header',
          locals: { upload: }
        )
      end

      def _broadcast_products_section
        return unless upload.products.any?

        _broadcast_products_header
        _remove_products_loading_skeletons
      end

      def _broadcast_products_header
        Turbo::StreamsChannel.broadcast_replace_to(
          "upload_#{upload.id}",
          target: 'products-header',
          partial: 'uploads/products_header',
          locals: { upload: }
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
