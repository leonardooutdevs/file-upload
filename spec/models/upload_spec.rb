# == Schema Information
#
# Table name: uploads
#
#  id             :integer          not null, primary key
#  filename       :string           not null
#  status         :string           default("pending"), not null
#  processed_rows :integer          default("0")
#  error_logs     :text             default("{}"), is an Array
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_uploads_on_status  (status)
#

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Upload, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:products).dependent(:destroy) }
    it { is_expected.to have_many(:currency_snapshots).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:filename) }
    it { is_expected.to validate_presence_of(:status) }
    it { is_expected.to validate_inclusion_of(:status).in_array(Upload::STATUSES) }
    it { is_expected.to validate_numericality_of(:processed_rows).is_greater_than_or_equal_to(0) }
  end

  describe 'constants' do
    it 'defines valid statuses' do
      expect(Upload::STATUSES).to eq(%w[pending processing completed failed])
    end
  end
end
