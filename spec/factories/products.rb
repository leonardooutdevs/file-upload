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

FactoryBot.define do
  factory :product do
    name { "Product #{Faker::Commerce.product_name}" }
    sku { Faker::Barcode.ean(13) }
    price { Faker::Commerce.price(range: 10.0..500.0) }
    expiration_date { Faker::Date.forward(days: 365) }
    association :upload
  end
end
