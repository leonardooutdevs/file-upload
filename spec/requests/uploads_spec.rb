# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Uploads', type: :request do
  describe 'GET /uploads/new' do
    subject(:get_new) { get new_upload_path }

    context 'when there are no uploads' do
      it_behaves_like 'a request'

      it do
        get_new
        expect(assigns(:uploads)).to be_empty
      end
    end

    context 'when there are uploads' do
      let!(:uploads) { create_list(:upload, 7) }

      it_behaves_like 'a request'

      it do
        get_new
        expect(assigns(:uploads).size).to eq(5)
      end

      it do
        get_new
        expect(assigns(:uploads).map(&:id)).to eq(uploads.last(5).map(&:id).reverse)
      end

      it do
        get_new
        assigned_ids = assigns(:uploads).map(&:id)
        expect(assigned_ids).to eq(assigned_ids.sort.reverse)
      end
    end

    context 'when there are exactly 5 uploads' do
      let!(:uploads) { create_list(:upload, 5) }

      it_behaves_like 'a request'

      it do
        get_new
        expect(assigns(:uploads).size).to eq(5)
      end

      it do
        get_new
        expect(assigns(:uploads).map(&:id)).to eq(uploads.map(&:id).reverse)
      end
    end

    context 'when there are fewer than 5 uploads' do
      let!(:uploads) { create_list(:upload, 3) }

      it_behaves_like 'a request'

      it do
        get_new
        expect(assigns(:uploads).size).to eq(3)
      end

      it do
        get_new
        expect(assigns(:uploads).map(&:id)).to eq(uploads.map(&:id).reverse)
      end
    end
  end

  describe 'GET /uploads/:id' do
    subject(:get_show) { get upload_path(id) }

    context 'when upload exists' do
      let!(:upload) { create(:upload) }
      let(:id) { upload.id }

      it_behaves_like 'a request'

      it do
        get_show
        expect(assigns(:upload)).to eq(upload)
      end
    end
  end

  describe 'POST /uploads' do
    subject(:post_create) { post uploads_path, params: }

    let(:csv_file) do
      fixture_file_upload(
        Rails.root.join('spec/fixtures/files/products.csv'),
        'text/csv'
      )
    end

    context 'with valid file' do
      let(:params) { { upload: { file: csv_file } } }

      it_behaves_like 'a request', :redirect

      it do
        expect { post_create }
          .to change(Upload, :count).by(1)
          .and have_enqueued_job(Uploads::FileProcessJob)
      end

      it do
        post_create
        expect(response).to redirect_to(upload_path(Upload.last))
      end

      it do
        post_create
        expect(flash[:notice]).to eq(I18n.t('uploads.created'))
      end
    end

    context 'with invalid params (no file)' do
      let(:params) { { upload: { file: nil } } }

      it_behaves_like 'a request', :unprocessable_entity

      it do
        expect { post_create }.not_to change(Upload, :count)
      end

      it do
        expect { post_create }.not_to have_enqueued_job(Uploads::FileProcessJob)
      end
    end
  end
end
