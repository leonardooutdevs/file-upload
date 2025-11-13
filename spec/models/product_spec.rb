# == Schema Information
#
# Table name: products
#
#  id              :integer          not null, primary key
#  name            :string           not null
#  sku             :string           not null
#  price           :decimal(10, 2)   not null
#  expiration_date :date             not null
#  upload_id       :integer          not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_products_on_expiration_date    (expiration_date)
#  index_products_on_sku                (sku)
#  index_products_on_sku_and_upload_id  (sku,upload_id) UNIQUE
#  index_products_on_upload_id          (upload_id)
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:upload) }
    it { is_expected.to have_many(:currency_snapshots).through(:upload) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:sku) }
    it { is_expected.to validate_presence_of(:price) }
    it { is_expected.to validate_presence_of(:expiration_date) }

    it { is_expected.to validate_numericality_of(:price).is_greater_than(0) }

    it do
      product = create(:product, sku: 'ABC123')
      expect(product).to validate_uniqueness_of(:sku).scoped_to(:upload_id)
    end
  end
end
