# frozen_string_literal: true

# Handles upload views
class UploadsController < ApplicationController
  def show
    @upload = Upload.find(params[:id])
  end

  def new
    @upload = Upload.new
  end

  def create
    @upload = Upload.new(upload_params)

    if @upload.save
      Uploads::FileProcessJob.perform_later(@upload.id)
      redirect_to upload_path(@upload), notice: t('uploads.created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def upload_params
    params.expect(upload: [:file])
  end
end
