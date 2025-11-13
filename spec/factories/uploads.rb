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

FactoryBot.define do
  factory :upload do
    filename { "products_#{SecureRandom.hex(4)}.csv" }
    status { 'pending' }
    processed_rows { 0 }
    error_logs { [] }

    after(:build) do |upload|
      file_path = Rails.root.join('spec/fixtures/files/products.csv')

      upload.file.attach(
        io: File.open(file_path),
        filename: upload.filename,
        content_type: 'text/csv'
      )
    end

    trait :without_file do
      after(:build) do |upload|
        upload.file.purge if upload.file.attached?
      end
    end
  end
end
