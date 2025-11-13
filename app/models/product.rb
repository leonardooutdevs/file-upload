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

# Represents a product from a CSV upload
class Product < ApplicationRecord
  belongs_to :upload, touch: true
  has_many :currency_snapshots, through: :upload

  validates :name, presence: true
  validates :sku, presence: true, uniqueness: { scope: :upload_id }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :expiration_date, presence: true

  after_create_commit :_broadcast_new_product

  def self.ransackable_attributes(_auth_object = nil)
    %w[created_at expiration_date id name price sku updated_at upload_id]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[upload]
  end

  private

  def _broadcast_new_product
    Products::Broadcasts::Create.call(self)
  end
end
