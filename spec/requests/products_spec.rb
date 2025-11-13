# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Products', type: :request do
  describe 'GET /products' do
    subject(:get_index) { get products_path, params: }

    let(:params) { {} }

    context 'without filters' do
      before { create(:product) }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products)).not_to be_empty
      end

      it do
        get_index
        expect(assigns(:q)).to be_present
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
        expect(assigns(:products).size).to eq(2)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:name)).to contain_exactly(apple_juice.name, orange_juice.name)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:name)).not_to include(banana_smoothie.name)
      end
    end

    context 'when filtering by SKU' do
      let!(:product_a) { create(:product, sku: 'SKU-AAA-123') }
      let!(:product_b) { create(:product, sku: 'SKU-BBB-456') }
      let!(:product_c) { create(:product, sku: 'ABC-CCC-789') }

      let(:params) { { q: { sku_cont: 'SKU' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).size).to eq(2)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to contain_exactly(product_a.id, product_b.id)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).not_to include(product_c.id)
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
        expect(assigns(:products).size).to eq(1)
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(medium_product)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).not_to include(cheap_product.id)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).not_to include(expensive_product.id)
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
        expect(assigns(:products).size).to eq(2)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to contain_exactly(expires_soon.id, expires_later.id)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).not_to include(expired_product.id)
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
        expect(assigns(:products).size).to eq(3)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:name)).to eq([apple_product.name, mango_product.name, zebra_product.name])
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(apple_product)
      end

      it do
        get_index
        expect(assigns(:products).last).to eq(zebra_product)
      end
    end

    context 'when sorting by name descending' do
      let!(:zebra_product) { create(:product, name: 'Zebra Product') }
      let!(:apple_product) { create(:product, name: 'Apple Product') }
      let!(:mango_product) { create(:product, name: 'Mango Product') }

      let(:params) { { q: { s: 'name desc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).pluck(:name)).to eq([zebra_product.name, mango_product.name, apple_product.name])
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(zebra_product)
      end

      it do
        get_index
        expect(assigns(:products).last).to eq(apple_product)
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
        expect(assigns(:products).size).to eq(3)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to eq([expensive.id, medium.id, cheap.id])
      end

      it do
        get_index
        expect(assigns(:products).first.price).to eq(100.00)
      end

      it do
        get_index
        expect(assigns(:products).last.price).to eq(10.00)
      end
    end

    context 'when sorting by price ascending' do
      let!(:cheap) { create(:product, price: 10.00) }
      let!(:expensive) { create(:product, price: 100.00) }
      let!(:medium) { create(:product, price: 50.00) }

      let(:params) { { q: { s: 'price asc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to eq([cheap.id, medium.id, expensive.id])
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(cheap)
      end

      it do
        get_index
        expect(assigns(:products).last).to eq(expensive)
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
        expect(assigns(:products).size).to eq(3)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to eq([expires_soon.id, expires_middle.id, expires_later.id])
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(expires_soon)
      end

      it do
        get_index
        expect(assigns(:products).last).to eq(expires_later)
      end
    end

    context 'when sorting by expiration date descending' do
      let!(:expires_later) { create(:product, expiration_date: 30.days.from_now) }
      let!(:expires_soon) { create(:product, expiration_date: 7.days.from_now) }
      let!(:expires_middle) { create(:product, expiration_date: 15.days.from_now) }

      let(:params) { { q: { s: 'expiration_date desc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to eq([expires_later.id, expires_middle.id, expires_soon.id])
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(expires_later)
      end

      it do
        get_index
        expect(assigns(:products).last).to eq(expires_soon)
      end
    end

    context 'when paginating without page param' do
      before { create_list(:product, 30) }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).size).to eq(25)
      end

      it do
        get_index
        expect(assigns(:products).current_page).to eq(1)
      end

      it do
        get_index
        expect(assigns(:products).total_pages).to eq(2)
      end
    end

    context 'when paginating and requesting page 2' do
      before { create_list(:product, 30) }

      let(:params) { { page: 2 } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).size).to eq(5)
      end

      it do
        get_index
        expect(assigns(:products).current_page).to eq(2)
      end
    end

    context 'when changing items per page to 50' do
      before { create_list(:product, 30) }

      let(:params) { { per: 50 } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).size).to eq(30)
      end

      it do
        get_index
        expect(assigns(:products).total_pages).to eq(1)
      end
    end

    context 'when using per: 10' do
      before { create_list(:product, 30) }

      let(:params) { { per: 10 } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).size).to eq(10)
      end

      it do
        get_index
        expect(assigns(:products).total_pages).to eq(3)
      end
    end

    context 'with combined filters and sorting' do
      let!(:cheap_apple) { create(:product, name: 'Apple Juice', price: 5.00) }
      let!(:expensive_apple) { create(:product, name: 'Apple Pie', price: 25.00) }
      let!(:cheap_banana) { create(:product, name: 'Banana Smoothie', price: 8.00) }

      let(:params) { { q: { name_cont: 'Apple', s: 'price asc' } } }

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).size).to eq(2)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).to eq([cheap_apple.id, expensive_apple.id])
      end

      it do
        get_index
        expect(assigns(:products).first).to eq(cheap_apple)
      end

      it do
        get_index
        expect(assigns(:products).pluck(:id)).not_to include(cheap_banana.id)
      end
    end

    context 'when product has currency snapshots' do
      let!(:upload) { create(:upload) }

      before do
        create(:product, upload:)
        create(:currency_snapshot, upload:, currency_code: 'BRL', rate: 5.5)
        create(:currency_snapshot, upload:, currency_code: 'EUR', rate: 0.92)
      end

      it_behaves_like 'a request'

      it do
        get_index
        expect(assigns(:products).first.currency_snapshots.size).to eq(2)
      end

      it do
        get_index
        expect(assigns(:products).first.currency_snapshots.pluck(:currency_code)).to contain_exactly('BRL', 'EUR')
      end
    end
  end
end
