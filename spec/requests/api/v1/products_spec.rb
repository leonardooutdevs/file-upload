# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Products', type: :request do
  describe 'GET index' do
    subject(:get_index) { get api_v1_products_path, params: }

    let(:params) { {} }

    let(:expected_response) do
      {
        'id' => a_kind_of(Integer),
        'name' => a_kind_of(String),
        'sku' => a_kind_of(String),
        'price' => a_kind_of(String),
        'expiration_date' => a_kind_of(String),
        'upload_id' => a_kind_of(Integer),
        'created_at' => a_kind_of(String),
        'updated_at' => a_kind_of(String),
        'currency_snapshots' => all(
          a_kind_of(Hash).and(
            include(
              'id' => a_kind_of(Integer),
              'currency_code' => a_kind_of(String),
              'rate' => a_kind_of(String),
              'base_currency' => a_kind_of(String)
            )
          )
        )
      }
    end

    context 'without filters' do
      before { create(:product) }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data).to all(include(expected_response))
      end
    end

    context 'when filtering by name' do
      let!(:apple_juice) { create(:product, name: 'Apple Juice') }
      let!(:orange_juice) { create(:product, name: 'Orange Juice') }
      let!(:banana_smoothie) { create(:product, name: 'Banana Smoothie') }

      let(:params) { { q: { name_cont: 'Juice' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data.size).to eq(2)
      end

      it do
        get_index
        expect(data.pluck('name')).to contain_exactly(apple_juice.name, orange_juice.name)
      end

      it do
        get_index
        expect(data.pluck('name')).not_to include(banana_smoothie.name)
      end
    end

    context 'when filtering by price range' do
      let!(:cheap_product) { create(:product, price: 5.00) }
      let!(:medium_product) { create(:product, price: 15.00) }
      let!(:expensive_product) { create(:product, price: 50.00) }

      let(:params) { { q: { price_gteq: 10, price_lteq: 20 } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data.size).to eq(1)
      end

      it do
        get_index
        expect(data.first['price']).to eq(medium_product.price.to_s)
      end

      it do
        get_index
        expect(data.pluck('id')).not_to include(cheap_product.id)
      end

      it do
        get_index
        expect(data.pluck('id')).not_to include(expensive_product.id)
      end
    end

    context 'when filtering by expiration date' do
      let!(:expired_product) { create(:product, expiration_date: 1.day.ago) }
      let!(:expires_soon) { create(:product, expiration_date: 7.days.from_now) }
      let!(:expires_later) { create(:product, expiration_date: 30.days.from_now) }

      let(:params) { { q: { expiration_date_gteq: Time.zone.today } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data.size).to eq(2)
      end

      it do
        get_index
        expect(data.pluck('id')).to contain_exactly(expires_soon.id, expires_later.id)
      end

      it do
        get_index
        expect(data.pluck('id')).not_to include(expired_product.id)
      end
    end

    context 'when sorting by name ascending' do
      let!(:zebra_product) { create(:product, name: 'Zebra Product') }
      let!(:apple_product) { create(:product, name: 'Apple Product') }
      let!(:mango_product) { create(:product, name: 'Mango Product') }

      let(:params) { { q: { s: 'name asc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data.size).to eq(3)
      end

      it do
        get_index
        expect(data.pluck('name')).to eq([apple_product.name, mango_product.name, zebra_product.name])
      end

      it do
        get_index
        expect(data.first['id']).to eq(apple_product.id)
      end

      it do
        get_index
        expect(data.last['id']).to eq(zebra_product.id)
      end
    end

    context 'when sorting by price descending' do
      let!(:cheap) { create(:product, price: 10.00) }
      let!(:expensive) { create(:product, price: 100.00) }
      let!(:medium) { create(:product, price: 50.00) }

      let(:params) { { q: { s: 'price desc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data.size).to eq(3)
      end

      it do
        get_index
        expect(data.pluck('id')).to eq([expensive.id, medium.id, cheap.id])
      end

      it do
        get_index
        expect(data.first['price']).to eq('100.0')
      end

      it do
        get_index
        expect(data.last['price']).to eq('10.0')
      end
    end

    context 'when sorting by expiration date ascending' do
      let!(:expires_later) { create(:product, expiration_date: 30.days.from_now) }
      let!(:expires_soon) { create(:product, expiration_date: 7.days.from_now) }
      let!(:expires_middle) { create(:product, expiration_date: 15.days.from_now) }

      let(:params) { { q: { s: 'expiration_date asc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(data.size).to eq(3)
      end

      it do
        get_index
        expect(data.pluck('id')).to eq([expires_soon.id, expires_middle.id, expires_later.id])
      end

      it do
        get_index
        expect(data.first['id']).to eq(expires_soon.id)
      end

      it do
        get_index
        expect(data.last['id']).to eq(expires_later.id)
      end
    end

    context 'when product has multiple currency snapshots' do
      let!(:upload) { create(:upload) }

      before do
        create(:product, upload:)
        create(:currency_snapshot, upload:, currency_code: 'BRL', rate: 5.5)
        create(:currency_snapshot, upload:, currency_code: 'EUR', rate: 0.92)
      end

      it_behaves_like 'a request'

      it 'includes all currency snapshots', :aggregate_failures do
        get_index
        snapshots = data.first['currency_snapshots']

        expect(snapshots.size).to eq(2)
        expect(snapshots.pluck('currency_code')).to contain_exactly('BRL', 'EUR')
      end
    end
  end
end
