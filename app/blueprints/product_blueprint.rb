# frozen_string_literal: true

# Serializer for Product model
class ProductBlueprint < ApplicationBlueprint
  identifier :id

  fields :name, :sku, :price, :expiration_date, :upload_id, :created_at, :updated_at

  association :currency_snapshots, blueprint: CurrencySnapshotBlueprint
end
