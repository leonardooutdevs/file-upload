# frozen_string_literal: true

# Serializer for CurrencySnapshot model
class CurrencySnapshotBlueprint < Blueprinter::Base
  identifier :id

  fields :currency_code, :rate, :base_currency
end
