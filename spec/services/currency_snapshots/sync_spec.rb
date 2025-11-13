# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CurrencySnapshots::Sync do
  describe '#call' do
    subject(:call) { described_class.call(upload) }

    let(:upload) { create(:upload) }

    context 'when syncing successfully' do
      before do
        stub_request(:get, %r{/currencies/usd})
          .to_return(
            body: file_fixture('exchange_api/usd_base_response.json').read,
            status: 200
          )
      end

      it 'creates 5 snapshots associated with upload', :aggregate_failures do
        expect { call }
          .to change(CurrencySnapshot, :count).by(5)
          .and change { upload.reload.currency_snapshots.count }.by(5)

        expect(upload.currency_snapshots.pluck(:currency_code))
          .to contain_exactly('1INCH', 'AAVE', 'ADA', 'AED', 'AFN')
      end
    end

    context 'when API returns less than 5 currencies' do
      before do
        stub_request(:get, %r{/currencies/usd})
          .to_return(status: 200, body: { usd: { brl: 5.5, eur: 0.92 } }.to_json)
      end

      it do
        expect { call }.to change(CurrencySnapshot, :count).by(2)
      end
    end

    context 'when API fails' do
      before do
        stub_request(:get, %r{/currencies/usd}).to_return(status: 500)
      end

      it do
        expect { call }
          .to raise_error(StandardError)
          .and not_change(CurrencySnapshot, :count)
      end
    end

    context 'when upload already has snapshots' do
      before do
        create(:currency_snapshot, upload:, currency_code: 'BRL', rate: 5.5)
        stub_request(:get, %r{/currencies/usd})
          .to_return(
            body: file_fixture('exchange_api/usd_base_response.json').read,
            status: 200
          )
      end

      it 'adds new snapshots and keeps existing ones', :aggregate_failures do
        expect { call }.to change { upload.reload.currency_snapshots.count }.by(5)
        expect(upload.currency_snapshots.pluck(:currency_code)).to include('BRL')
      end
    end

    context 'when duplicate currency exists' do
      before do
        create(:currency_snapshot, upload:, currency_code: '1INCH', rate: 4.5)
        stub_request(:get, %r{/currencies/usd})
          .to_return(
            body: file_fixture('exchange_api/usd_base_response.json').read,
            status: 200
          )
      end

      it do
        expect { call }.to raise_error(ActiveRecord::RecordInvalid)
      end
    end
  end
end
