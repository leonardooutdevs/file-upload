# frozen_string_literal: true

# Serializer for CurrencySnapshot model
class CurrencySnapshotBlueprint < ApplicationBlueprint
  identifier :id

  fields :currency_code, :rate, :base_currency
end
