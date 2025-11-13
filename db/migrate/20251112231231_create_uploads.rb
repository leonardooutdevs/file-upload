class CreateUploads < ActiveRecord::Migration[8.0]
  def change
    create_table :uploads do |t|
      t.string :filename, null: false
      t.string :status, null: false, default: 'pending'
      t.integer :processed_rows, default: 0
      t.text :error_logs, array: true, default: []

      t.index :status

      t.timestamps
    end
  end
end
