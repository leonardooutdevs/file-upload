# frozen_string_literal: true

require 'rest-client'

module ExchangeApi
  # Fetches exchange rates from the ExchangeRate-API
  class FetchRates < ApplicationService
    HOST = 'https://cdn.jsdelivr.net'
    BASE_CURRENCY = 'usd'

    def call
      cache_key = "exchange_rates_#{BASE_CURRENCY}"
      
      if Rails.env.development?
        Rails.cache.fetch(cache_key, expires_in: 1.hour) { _fetch_rates }
      else
        _fetch_rates
      end
    end

    private

    def _fetch_rates
      response = RestClient.get(_url)
      data = JSON.parse(response.body)
      Dto.wrap(data)
    rescue RestClient::Exception, JSON::ParserError => e
      raise StandardError, "Failed to fetch exchange rates: #{e.message}"
    end

    def _url
      "#{HOST}/npm/@fawazahmed0/currency-api@latest/v1/currencies/#{BASE_CURRENCY}.json"
    end

    # Data Transfer Object for exchange rates response
    class Dto
      include ActiveModel::Model
      include ActiveModel::Attributes

      attribute :currency_code, :string
      attribute :rate, :decimal

      def self.wrap(response)
        base_key = BASE_CURRENCY.downcase
        rates = response[base_key] || {}

        rates.map do |currency_code, rate|
          new(currency_code: currency_code.upcase, rate:)
        end
      end

      def to_currency_snapshot
        {
          currency_code:,
          rate:,
          base_currency: BASE_CURRENCY
        }
      end
    end
  end
end
