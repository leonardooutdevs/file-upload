# frozen_string_literal: true

module CurrencySnapshots
  module Broadcasts
    # Broadcast Turbo Stream updates when a new CurrencySnapshot is created
    class Create
      def self.call(...) = new(...).call

      def initialize(snapshot)
        @snapshot = snapshot
      end

      def call
        return unless snapshot.upload.processing?

        _broadcast_snapshot_to_mobile
        _broadcast_snapshot_to_desktop
      end

      private

      attr_reader :snapshot

      def _broadcast_snapshot_to_mobile
        Turbo::StreamsChannel.broadcast_prepend_to(
          "upload_#{snapshot.upload_id}",
          target: 'currency-snapshots-list-mobile',
          partial: 'currency_snapshots/mobile_item',
          locals: { snapshot: }
        )
      end

      def _broadcast_snapshot_to_desktop
        Turbo::StreamsChannel.broadcast_prepend_to(
          "upload_#{snapshot.upload_id}",
          target: 'currency-snapshots-grid-desktop',
          partial: 'currency_snapshots/desktop_card',
          locals: { snapshot: }
        )
      end
    end
  end
end
