# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExchangeApi::FetchRates do
  describe '#call' do
    subject(:call) { described_class.call }

    context 'when API request succeeds' do
      before do
        stub_request(:get, %r{/currencies/usd})
          .to_return(
            body: file_fixture('exchange_api/usd_base_response.json').read,
            status: 200
          )
      end

      it 'returns array of DTOs with parsed data', :aggregate_failures do
        expect(call).to all(be_a(ExchangeApi::FetchRates::Dto))
        expect(call.size).to eq(10)
        expect(call.first.currency_code).to eq('1INCH')
        expect(call.first.rate).to be_a(BigDecimal)
      end
    end

    context 'when API fails' do
      it 'raises error on 500', :aggregate_failures do
        stub_request(:get, %r{/currencies/usd}).to_return(status: 500)
        expect { call }.to raise_error(StandardError, /Failed to fetch exchange rates/)
      end

      it 'raises error on timeout' do
        stub_request(:get, %r{/currencies/usd}).to_timeout
        expect { call }.to raise_error(StandardError, /Failed to fetch exchange rates/)
      end

      it 'raises error on invalid JSON' do
        stub_request(:get, %r{/currencies/usd}).to_return(status: 200, body: 'invalid')
        expect { call }.to raise_error(StandardError, /Failed to fetch exchange rates/)
      end
    end

    context 'when API returns unexpected data' do
      it 'returns empty array when response is empty' do
        stub_request(:get, %r{/currencies/usd}).to_return(status: 200, body: '{}')
        expect(call).to eq([])
      end

      it 'returns empty array when usd key is missing' do
        stub_request(:get, %r{/currencies/usd})
          .to_return(status: 200, body: { eur: { brl: 5.5 } }.to_json)
        expect(call).to eq([])
      end
    end
  end

  describe 'Dto#to_currency_snapshot' do
    it 'returns hash with required fields', :aggregate_failures do
      dto = described_class::Dto.new(currency_code: 'BRL', rate: 5.5)
      snapshot = dto.to_currency_snapshot

      expect(snapshot[:currency_code]).to eq('BRL')
      expect(snapshot[:rate]).to eq(5.5)
      expect(snapshot[:base_currency]).to eq('usd')
    end
  end
end
