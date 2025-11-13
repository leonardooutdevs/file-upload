# frozen_string_literal: true

require 'csv'
require 'digest'

module Uploads
  # Service to process uploaded CSV files in batches
  class FileProcess < ApplicationService
    BATCH_SIZE = 1000
    MAX_ERRORS = 100

    def initialize(file, upload)
      super()

      @csv = CSV.new(file, headers: true, header_converters: :symbol, col_sep: ';')
      @upload = upload
    end

    def call
      _skip_already_processed_rows
      _process_rows_in_batches
    end

    private

    attr_reader :csv, :upload

    def _skip_already_processed_rows
      upload.processed_rows.times { csv.shift }
    end

    def _process_rows_in_batches
      processed_count = upload.processed_rows

      csv.lazy.each_slice(BATCH_SIZE) do |batch|
        _process_batch(batch)
        processed_count += batch.size
        upload.update!(processed_rows: processed_count)
      end
    end

    def _process_batch(batch)
      products_data = batch.map.with_index do |row, index|
        row_number = upload.processed_rows + index + 1
        RowParser.call(row, upload, row_number)
      end.compact

      # rubocop:disable Rails/SkipsModelValidations
      Product.insert_all(products_data) if products_data.any?
      # rubocop:enable Rails/SkipsModelValidations
    end

    # Parses a single CSV row into product attributes
    class RowParser < ApplicationService
      def initialize(row, upload, row_number)
        super()

        @row = row
        @upload = upload
        @row_number = row_number
      end

      def call
        _build_product_data
      rescue StandardError => e
        _log_error(e)
        nil
      end

      private

      attr_reader :row, :upload, :row_number

      def _build_product_data
        data = {
          name: _extract_name,
          sku: _generate_sku,
          price: _extract_price,
          expiration_date: _extract_expiration_date,
          upload_id: upload.id
        }

        _validate_required_fields(data)
        data
      end

      def _validate_required_fields(data)
        raise ArgumentError, 'Missing required field: name' if data[:name].blank?
        raise ArgumentError, 'Missing required field: sku' if data[:sku].blank?
        raise ArgumentError, 'Missing required field: price' if data[:price].blank? || data[:price].zero?
        raise ArgumentError, 'Missing required field: expiration_date' if data[:expiration_date].blank?
      end

      def _extract_name
        return nil if row[:name].blank?

        row[:name].strip.split('#').first&.strip
      end

      def _generate_sku
        return nil if row[:name].blank?

        match = row[:name].match(/#\(([^)]*)\)/)
        extracted_sku = match ? match[1].strip : nil

        return extracted_sku if extracted_sku.present?

        _generate_sku_from_name
      end

      def _generate_sku_from_name
        base_name = row[:name].strip.split('#').first&.strip
        return nil if base_name.blank?

        normalized = base_name.force_encoding('UTF-8').parameterize.underscore.upcase
        hash_suffix = Digest::MD5.hexdigest("#{base_name}_#{row_number}")[0..7].upcase

        "#{normalized}_#{hash_suffix}"
      end

      def _extract_price
        return nil if row[:price].blank?

        cleaned_price = row[:price].to_s.gsub(/[$,]/, '').strip
        return nil if cleaned_price.blank?

        cleaned_price.to_f
      end

      def _extract_expiration_date
        return nil if row[:expiration].blank?

        Date.strptime(row[:expiration], '%m/%d/%Y')
      rescue ArgumentError
        nil
      end

      def _log_error(error)
        current_errors = upload.error_logs.size
        return if current_errors >= FileProcess::MAX_ERRORS

        error_message = "Row #{row_number}: #{error.class} - #{error.message}"
        upload.error_logs += [error_message]

        if current_errors + 1 == FileProcess::MAX_ERRORS
          limit_msg = "Maximum error limit (#{FileProcess::MAX_ERRORS}) reached. Further errors will not be logged."
          upload.error_logs += [limit_msg]
        end

        upload.save
      end
    end
  end
end
