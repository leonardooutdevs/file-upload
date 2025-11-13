# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Uploads::FileProcessJob do
  describe '#perform' do
    subject(:perform) { described_class.new.perform(upload.id) }

    let(:upload) { create(:upload) }

    context 'when processing succeeds' do
      before do
        allow(Uploads::FileProcess).to receive(:call)
        allow(CurrencySnapshots::Sync).to receive(:call)
      end

      it do
        perform
        expect(Uploads::FileProcess).to have_received(:call)
      end

      it do
        expect { perform && upload.reload }
          .to change(upload, :status).from('pending').to('completed')
      end

      it 'sets status to processing before calling service' do
        allow(Uploads::FileProcess).to receive(:call) do
          expect(upload.reload.status).to eq('processing')
        end
        perform
      end

      it do
        expect { perform && upload.reload }
          .not_to change(upload, :error_logs)
      end

      it 'calls service with file and upload' do
        perform
        expect(Uploads::FileProcess).to have_received(:call).with(
          anything,
          upload
        )
      end
    end

    context 'when FileProcess raises StandardError' do
      let(:error_message) { 'Something went wrong' }

      before do
        allow(Uploads::FileProcess).to receive(:call)
          .and_raise(StandardError, error_message)
        allow(CurrencySnapshots::Sync).to receive(:call)
      end

      it do
        expect { perform && upload.reload }
          .to change(upload, :status).from('pending').to('failed')
      end

      it do
        expect { perform && upload.reload }
          .to change { upload.reload.error_logs.size }.from(0).to(1)
      end

      it 'logs error with class and message', :aggregate_failures do
        perform
        upload.reload
        expect(upload.error_logs.last).to include('StandardError')
        expect(upload.error_logs.last).to include(error_message)
      end

      it 'does not raise error' do
        expect { perform }.not_to raise_error
      end
    end

    context 'when FileProcess raises ArgumentError' do
      let(:error_message) { 'Invalid argument' }

      before do
        allow(Uploads::FileProcess).to receive(:call)
          .and_raise(ArgumentError, error_message)
        allow(CurrencySnapshots::Sync).to receive(:call)
      end

      it do
        expect { perform && upload.reload }
          .to change(upload, :status).from('pending').to('failed')
      end

      it 'logs ArgumentError with message', :aggregate_failures do
        perform
        upload.reload
        expect(upload.error_logs.last).to include('ArgumentError')
        expect(upload.error_logs.last).to include(error_message)
      end
    end

    context 'when upload has previous errors' do
      let(:upload) { create(:upload, error_logs: ['Previous error']) }

      before do
        allow(Uploads::FileProcess).to receive(:call)
          .and_raise(StandardError, 'New error')
        allow(CurrencySnapshots::Sync).to receive(:call)
      end

      it do
        expect { perform && upload.reload }
          .to change { upload.reload.error_logs.size }.from(1).to(2)
      end

      it 'preserves previous errors' do
        perform
        upload.reload
        expect(upload.error_logs).to include('Previous error')
      end
    end

    context 'when upload is already processing' do
      let(:upload) { create(:upload, status: :processing) }
      let(:service_double) { instance_double(Uploads::FileProcess, call: true) }

      before do
        allow(Uploads::FileProcess).to receive(:call)
        allow(CurrencySnapshots::Sync).to receive(:call)
      end

      it do
        expect { perform && upload.reload }
          .to change(upload, :status).from('processing').to('completed')
      end

      it 'still processes the file' do
        perform
        expect(Uploads::FileProcess).to have_received(:call)
      end
    end

    context 'when upload is already completed' do
      let(:upload) { create(:upload, status: :completed) }

      before do
        allow(Uploads::FileProcess).to receive(:call)
        allow(CurrencySnapshots::Sync).to receive(:call)
      end

      it 'reprocesses the upload' do
        expect { perform && upload.reload }
          .not_to change(upload, :status).from('completed')
      end

      it 'calls FileProcess again' do
        perform
        expect(Uploads::FileProcess).to have_received(:call)
      end
    end

    context 'when upload does not exist' do
      it 'raises RecordNotFound' do
        expect { described_class.new.perform(999_999) }
          .to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
