# frozen_string_literal: true

module Uploads
  # Background job to process uploaded CSV files
  class FileProcessJob < ApplicationJob
    queue_as :default

    def perform(upload_id)
      @upload = Upload.find(upload_id)

      upload.processing!

      upload.file.open { ::Uploads::FileProcess.call(_1, upload) }
      ::CurrencySnapshots::Sync.call(upload)

      upload.reload.completed!
    rescue ActiveRecord::RecordNotFound
      raise
    rescue StandardError => e
      _handle_error(e)
    end

    private

    attr_reader :upload

    def _handle_error(error)
      error_message = "#{error.class}: #{error.message}"

      upload.error_logs += [error_message]
      upload.failed!
    end
  end
end
