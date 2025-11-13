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

# Represents a CSV file upload with associated products and currency snapshots
class Upload < ApplicationRecord
  enum :status, {
    pending: 'pending',
    processing: 'processing',
    completed: 'completed',
    failed: 'failed'
  }

  has_one_attached :file
  has_many :products, dependent: :destroy
  has_many :currency_snapshots, dependent: :destroy

  validates :filename, presence: true
  validates :processed_rows, numericality: { greater_than_or_equal_to: 0 }
  validates :file, presence: true

  before_validation :set_filename
  after_update_commit :_broadcast_update

  private

  def set_filename
    self.filename ||= file&.filename&.to_s
  end

  def _broadcast_update
    Uploads::Broadcasts::Update.call(self)
  end
end
