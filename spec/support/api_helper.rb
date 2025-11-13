# frozen_string_literal: true

module ApiHelper
  def data
    return if response.body.blank?

    Data.new(JSON.parse(response.body, symbolize_names: true)).call
  end

  class Data
    HASH_MAP = {
      Hash => ->(json) { json.with_indifferent_access },
      Array => ->(json) { json.map(&:with_indifferent_access) }
    }.freeze

    def initialize(json)
      @json = json.is_a?(Hash) ? (json[:data].presence || json) : json
    end

    def call
      HASH_MAP[json.class].call(json)
    end

    attr_reader :json
  end
end
