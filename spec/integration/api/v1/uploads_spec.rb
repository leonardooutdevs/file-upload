# frozen_string_literal: true

require 'swagger_helper'
require 'rails_helper'

RSpec.describe 'Uploads', type: :request do
  path '/api/v1/uploads/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'Upload ID'

    get 'Gets a single upload' do
      tags 'Uploads'
      produces 'application/json'

      response '200', 'upload found' do
        let!(:upload) { create(:upload) }
        let(:id) { upload.id }

        schema type: :object, properties: {
          data: {
            type: :object,
            properties: {
              id: { type: :integer },
              filename: { type: :string },
              status: { type: :string },
              processed_rows: { type: :integer },
              error_logs: { type: :array, items: { type: :string } },
              created_at: { type: :string },
              updated_at: { type: :string }
            },
            required: %w[id filename status processed_rows error_logs created_at updated_at]
          }
        }

        example 'application/json', 'Example response for single upload', {
          data: {
            id: 1,
            filename: 'products.csv',
            status: 'pending',
            processed_rows: 0,
            error_logs: [],
            created_at: '2025-11-13T12:00:00.000Z',
            updated_at: '2025-11-13T12:00:00.000Z'
          }
        }

        run_test!
      end

      response '404', 'upload not found' do
        let(:id) { 999_999 }

        schema type: :object, properties: {
          error: { type: :string }
        }

        example 'application/json', 'Example response when upload not found', {
          error: 'Resource not found'
        }

        run_test!
      end
    end
  end

  path '/api/v1/uploads' do
    post 'Creates an upload' do
      tags 'Uploads'
      consumes 'multipart/form-data'
      produces 'application/json'

      parameter name: :upload, in: :formData, schema: {
        type: :object,
        properties: {
          file: {
            type: :string,
            format: :binary,
            description: 'CSV file to upload'
          },
          filename: {
            type: :string,
            description: 'Name for the uploaded file'
          }
        },
        required: %w[file filename]
      }

      response '201', 'upload created' do
        let(:csv_file) { fixture_file_upload('products.csv', 'text/csv') }
        let(:upload) do
          {
            file: csv_file,
            filename: 'products.csv'
          }
        end

        schema type: :object, properties: {
          data: {
            type: :object,
            properties: {
              id: { type: :integer },
              filename: { type: :string },
              status: { type: :string },
              processed_rows: { type: :integer },
              error_logs: { type: :array, items: { type: :string } },
              created_at: { type: :string },
              updated_at: { type: :string }
            },
            required: %w[id filename status processed_rows error_logs created_at updated_at]
          }
        }

        example 'application/json', 'Example response for successful upload', {
          data: {
            id: 1,
            filename: 'products.csv',
            status: 'pending',
            processed_rows: 0,
            error_logs: [],
            created_at: '2025-11-13T12:00:00.000Z',
            updated_at: '2025-11-13T12:00:00.000Z'
          }
        }

        run_test!
      end

      response '422', 'invalid request - file missing' do
        let(:upload) do
          {
            filename: 'products.csv'
          }
        end

        schema type: :object, properties: {
          error: { type: :string }
        }

        example 'application/json', 'Example response when file is missing', {
          error: "File can't be blank"
        }

        run_test!
      end

      response '422', 'invalid request - filename blank' do
        let(:csv_file) { fixture_file_upload('products.csv', 'text/csv') }
        let(:upload) do
          {
            file: csv_file,
            filename: ''
          }
        end

        schema type: :object, properties: {
          error: { type: :string }
        }

        example 'application/json', 'Example response when filename is blank', {
          error: "Filename can't be blank"
        }

        run_test!
      end

      response '400', 'invalid request - upload param missing' do
        let(:upload) { nil }

        schema type: :object, properties: {
          error: { type: :string }
        }

        example 'application/json', 'Example response when upload param is missing', {
          error: 'param is missing or the value is empty or invalid: upload'
        }

        run_test!
      end
    end
  end
end
