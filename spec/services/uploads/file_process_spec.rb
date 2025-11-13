# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Uploads::FileProcess do
  describe '#call' do
    subject(:call) { upload.file.open { |file| described_class.call(file, upload) } }

    context 'when processing from scratch' do
      let(:upload) { create(:upload) }

      it do
        expect { call }
          .to change(Product, :count).from(0).to(10)
      end

      it do
        expect { call && upload.reload }
          .to change(upload, :error_logs).from([])
      end

      it do
        expect { call && upload.reload }
          .to change(upload, :processed_rows).from(0).to(12)
      end

      it 'creates products with valid names', :aggregate_failures do
        call
        names = Product.pluck(:name)
        expect(names).to include('Calypso - Lemonade')
        expect(names).to include('Cheese - Grana Padano')
        expect(names).to include('Cape Capensis - Fillet')
      end

      it 'creates products with SKUs from parentheses' do
        call
        product = Product.find_by(name: 'Calypso - Lemonade')
        expect(product.sku).to eq('4026987913289674')
      end

      it 'generates SKUs for empty parentheses' do
        call
        product = Product.find_by(name: 'Soup - Chicken And Wild Rice')
        expect(product.sku).to match(/SOUP_CHICKEN_AND_WILD_RICE_[A-F0-9]{8}/)
      end

      it 'handles emojis in SKU' do
        call
        product = Product.find_by(name: 'Salmon - Atlantic, No Skin')
        expect(product.sku).to eq('😍')
      end

      it 'handles unicode characters in SKU' do
        call
        product = Product.find_by(name: 'Fudge - Cream Fudge')
        expect(product.sku).to start_with('ثم نفس سقطت')
      end

      it 'handles special characters in name' do
        call
        product = Product.find_by(sku: '3586695264089064')
        expect(product.name).to eq('Alize Gold Passion')
      end

      it 'parses prices correctly' do
        call
        product = Product.find_by(name: 'Calypso - Lemonade')
        expect(product.price).to eq(115.55)
      end

      it 'parses dates in MM/DD/YYYY format' do
        call
        product = Product.find_by(name: 'Calypso - Lemonade')
        expect(product.expiration_date).to eq(Date.new(2023, 1, 11))
      end

      it 'logs error for missing expiration_date' do
        call
        upload.reload
        expect(upload.error_logs).to include(match(/Row 10.*expiration_date/))
      end

      it 'logs error for missing price' do
        call
        upload.reload
        expect(upload.error_logs).to include(match(/Row 12.*price/))
      end

      it do
        call
        upload.reload
        expect(upload.error_logs.size).to eq(2)
      end
    end

    context 'when resuming from partially processed upload' do
      let(:upload) { create(:upload, processed_rows: 5) }

      it do
        expect { call }
          .to change(Product, :count).from(0).to(5)
      end

      it do
        expect { call && upload.reload }
          .to change(upload, :processed_rows).from(5).to(12)
      end

      it 'skips already processed rows', :aggregate_failures do
        call
        names = Product.pluck(:name)
        skipped = ['Calypso - Lemonade', 'Cheese - Grana Padano', 'Fudge - Cream Fudge']
        expect(names).not_to include(*skipped)
        expect(names).to include('Salmon - Atlantic, No Skin')
      end

      it 'logs only new errors', :aggregate_failures do
        call
        upload.reload
        expect(upload.error_logs).to include(match(/Row 10.*expiration_date/))
        expect(upload.error_logs).to include(match(/Row 12.*price/))
      end
    end

    context 'when upload has previous errors' do
      let(:upload) { create(:upload, error_logs: ['Previous error']) }

      it do
        call
        upload.reload
        expect(upload.error_logs.size).to eq(3)
      end

      it 'preserves previous errors' do
        call
        upload.reload
        expect(upload.error_logs).to include('Previous error')
      end
    end

    context 'when processing near MAX_ERRORS limit' do
      let(:upload) { create(:upload, error_logs: Array.new(99, 'Old error')) }

      it do
        call
        upload.reload
        expect(upload.error_logs.size).to eq(101)
      end

      it 'adds limit warning message' do
        call
        upload.reload
        expect(upload.error_logs.last).to match(/Maximum error limit.*reached/)
      end
    end

    context 'when MAX_ERRORS already reached' do
      let(:upload) { create(:upload, error_logs: Array.new(101, 'Old error')) }

      it do
        call
        upload.reload
        expect(upload.error_logs.size).to eq(101)
      end

      it 'does not log new errors', :aggregate_failures do
        call
        upload.reload
        expect(upload.error_logs).not_to include(match(/Row 10/))
        expect(upload.error_logs).not_to include(match(/Row 12/))
      end
    end
  end
end
