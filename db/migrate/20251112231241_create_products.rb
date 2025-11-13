class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.string :sku, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.date :expiration_date, null: false
      t.references :upload, null: false, foreign_key: true

      t.index :sku
      t.index [:sku, :upload_id], unique: true
      t.index :expiration_date

      t.timestamps
    end
  end
end
