# frozen_string_literal: true

module CurrencySnapshots
  # Syncs currency rates for a given upload
  class Sync < ApplicationService
    CURRENCY_SERVICE = ExchangeApi::FetchRates

    def initialize(upload)
      super()

      @upload = upload
    end

    def call
      _fetch_rates
        .then { |rates| rates.first(5).each { |rate| _create_snapshot(rate) } }
    end

    private

    def _fetch_rates
      CURRENCY_SERVICE.call
    end

    def _create_snapshot(rate)
      CurrencySnapshot.create!(
        upload:,
        **rate.to_currency_snapshot
      )
    end

    attr_reader :upload
  end
end
