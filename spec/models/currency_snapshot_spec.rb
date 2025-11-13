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

require 'rails_helper'

RSpec.describe CurrencySnapshot, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:upload) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:currency_code) }
    it { is_expected.to validate_presence_of(:rate) }
    it { is_expected.to validate_presence_of(:base_currency) }

    it { is_expected.to validate_numericality_of(:rate).is_greater_than(0) }

    it do
      snapshot = create(:currency_snapshot, currency_code: 'BRL')
      expect(snapshot).to validate_uniqueness_of(:currency_code).scoped_to(:upload_id)
    end
  end
end
