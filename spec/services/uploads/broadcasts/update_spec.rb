# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Uploads::Broadcasts::Update do
  subject(:call) { described_class.call(upload) }

  let(:upload) { create(:upload) }

  before do
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    allow(Turbo::StreamsChannel).to receive(:broadcast_remove_to)
  end

  it do
    call

    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      "upload_#{upload.id}",
      hash_including(target: 'upload-status-badge')
    ).at_least(:once)
  end

  it do
    call

    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      "upload_#{upload.id}",
      hash_including(target: 'upload-info-stats')
    ).at_least(:once)
  end

  it do
    call

    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      "upload_#{upload.id}",
      hash_including(target: 'products-header')
    ).at_least(:once)
  end

  context 'when error logs changed' do
    before { allow(upload).to receive(:saved_change_to_error_logs?).and_return(true) }

    it do
      call

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "upload_#{upload.id}",
        hash_including(target: 'errors-section')
      )
    end
  end

  context 'when error logs did not change' do
    before { allow(upload).to receive(:saved_change_to_error_logs?).and_return(false) }

    it do
      call

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "upload_#{upload.id}",
        hash_including(target: 'errors-section')
      ).at_most(:once)
    end
  end

  context 'when upload is completed' do
    let(:upload) { create(:upload, :completed) }

    it do
      call

      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "upload_#{upload.id}",
        hash_including(target: 'products-section')
      ).at_least(:once)
    end

    context 'when currency snapshots exist' do
      before { create(:currency_snapshot, upload:) }

      it do
        call

        expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
          "upload_#{upload.id}",
          hash_including(target: 'currency-snapshots-section')
        )
      end
    end

    context 'when no currency snapshots exist' do
      it do
        call

        expect(Turbo::StreamsChannel).not_to have_received(:broadcast_replace_to).with(
          "upload_#{upload.id}",
          hash_including(target: 'currency-snapshots-section')
        )
      end
    end
  end

  context 'when upload is not completed' do
    let(:upload) { create(:upload, :processing) }

    it do
      call

      expect(Turbo::StreamsChannel).not_to have_received(:broadcast_replace_to).with(
        "upload_#{upload.id}",
        hash_including(target: 'products-section')
      )
    end

    it do
      call

      expect(Turbo::StreamsChannel).not_to have_received(:broadcast_replace_to).with(
        "upload_#{upload.id}",
        hash_including(target: 'currency-snapshots-section')
      )
    end
  end
end
