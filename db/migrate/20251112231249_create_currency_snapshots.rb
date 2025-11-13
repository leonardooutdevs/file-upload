class CreateCurrencySnapshots < ActiveRecord::Migration[8.0]
  def change
    create_table :currency_snapshots do |t|
      t.string :currency_code, null: false
      t.decimal :rate, precision: 15, scale: 6, null: false
      t.string :base_currency, null: false, default: 'USD'
      t.references :upload, null: false, foreign_key: true

      t.index :currency_code
      t.index [:upload_id, :currency_code], unique: true

      t.timestamps
    end
  end
end
