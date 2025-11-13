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

# Stores exchange rate snapshots captured at the time of upload
class CurrencySnapshot < ApplicationRecord
  belongs_to :upload

  validates :currency_code, presence: true, uniqueness: { scope: :upload_id }
  validates :rate, presence: true, numericality: { greater_than: 0 }
  validates :base_currency, presence: true

  after_create_commit :_broadcast_new_snapshot

  private

  def _broadcast_new_snapshot
    CurrencySnapshots::Broadcasts::Create.call(self)
  end
end
