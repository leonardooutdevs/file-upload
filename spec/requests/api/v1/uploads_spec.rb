# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Uploads', type: :request do
  describe 'GET /api/v1/uploads/:id' do
    subject(:get_show) { get api_v1_upload_path(id) }

    context 'when upload exists' do
      let!(:upload) { create(:upload) }
      let(:id) { upload.id }

      let(:expected_response) do
        {
          'id' => upload.id,
          'filename' => upload.filename,
          'status' => upload.status,
          'processed_rows' => upload.processed_rows,
          'error_logs' => upload.error_logs,
          'created_at' => a_kind_of(String),
          'updated_at' => a_kind_of(String)
        }
      end

      it_behaves_like 'a request'

      it do
        get_show
        expect(data).to include(expected_response)
      end
    end

    context 'when upload does not exist' do
      let(:id) { 999_999 }

      it_behaves_like 'a request', :not_found

      it do
        get_show
        expect(data['error']).to eq('Resource not found')
      end
    end
  end

  describe 'POST create' do
    subject(:post_create) { post api_v1_uploads_path, params: }

    context 'with valid params' do
      let(:csv_file) do
        fixture_file_upload('products.csv', 'text/csv')
      end

      let(:params) do
        {
          upload: {
            file: csv_file,
            filename: 'products.csv'
          }
        }
      end

      let(:expected_response) do
        {
          'id' => a_kind_of(Integer),
          'filename' => 'products.csv',
          'status' => 'pending',
          'processed_rows' => 0,
          'error_logs' => [],
          'created_at' => a_kind_of(String),
          'updated_at' => a_kind_of(String)
        }
      end

      it_behaves_like 'a request', :created

      it do
        post_create
        expect(data).to include(expected_response)
      end

      it do
        expect { post_create }
          .to change(Upload, :count).by(1)
          .and have_enqueued_job(Uploads::FileProcessJob).with(a_kind_of(Integer))
      end
    end

    context 'when file is missing' do
      let(:params) do
        {
          upload: {
            filename: 'products.csv'
          }
        }
      end

      it_behaves_like 'a request', :unprocessable_entity

      it do
        post_create
        expect(data['error']).to include("File can't be blank")
      end

      it do
        expect { post_create }
          .to not_change(Upload, :count)
          .and not_have_enqueued_job(Uploads::FileProcessJob)
      end
    end

    context 'when upload param is missing' do
      let(:params) { {} }

      it_behaves_like 'a request', :bad_request

      it do
        post_create
        expect(data['error']).to include('param is missing or the value is empty or invalid: upload')
      end

      it do
        expect { post_create }
          .to not_change(Upload, :count)
          .and not_have_enqueued_job(Uploads::FileProcessJob)
      end
    end

    context 'when filename is blank even with file attached' do
      let(:csv_file) do
        fixture_file_upload('products.csv', 'text/csv')
      end

      let(:params) do
        {
          upload: {
            file: csv_file,
            filename: ''
          }
        }
      end

      it_behaves_like 'a request', :unprocessable_entity

      it do
        post_create
        expect(data['error']).to include("Filename can't be blank")
      end

      it do
        expect { post_create }
          .to not_change(Upload, :count)
          .and not_have_enqueued_job(Uploads::FileProcessJob)
      end
    end
  end
end
