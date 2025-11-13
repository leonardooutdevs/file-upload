# == Schema Information
#
# Table name: currency_snapshots
#
#  id            :integer          not null, primary key
#  currency_code :string           not null
#  rate          :decimal(15, 6)   not null
#  base_currency :string           default("USD"), not null
#  upload_id     :integer          not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
# Indexes
#
#  index_currency_snapshots_on_currency_code                (currency_code)
#  index_currency_snapshots_on_upload_id                    (upload_id)
#  index_currency_snapshots_on_upload_id_and_currency_code  (upload_id,currency_code) UNIQUE
#

# frozen_string_literal: true

FactoryBot.define do
  factory :currency_snapshot do
    currency_code { %w[BRL EUR GBP JPY ARS].sample }
    rate { Faker::Number.decimal(l_digits: 1, r_digits: 6) }
    base_currency { 'USD' }
    association :upload
  end
end
