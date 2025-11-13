# frozen_string_literal: true

# Serializer for Upload model
class UploadBlueprint < Blueprinter::Base
  identifier :id

  fields :filename, :status, :processed_rows, :error_logs, :created_at, :updated_at
end
