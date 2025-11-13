# frozen_string_literal: true

module Api
  module V1
    # Handles CSV upload creation and status checking
    class UploadsController < BaseController
      def show
        upload = Upload.find(params[:id])
        render json: UploadBlueprint.render_as_hash(upload)
      end

      def create
        upload = Upload.new(_upload_params)

        if upload.save
          # TODO: Enqueue job to process CSV
          # Uploads::FileProcessJob.perform_later(upload.id)
          render json: UploadBlueprint.render_as_hash(upload), status: :created
        else
          render json: { error: upload.errors.full_messages.join(', ') }, status: :unprocessable_entity
        end
      end

      private

      def _upload_params
        params.expect(upload: %i[file filename])
      end
    end
  end
end
