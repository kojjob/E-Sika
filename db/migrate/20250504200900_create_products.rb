class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.string :slug, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :compare_at_price, precision: 10, scale: 2
      t.string :sku
      t.string :barcode
      t.string :status, default: 'draft' # draft, active, archived
      t.string :product_type, default: 'physical' # physical, digital, service, affiliate
      t.boolean :taxable, default: true
      t.decimal :weight, precision: 8, scale: 2
      t.string :weight_unit, default: 'kg' # kg, g, lb, oz
      
      t.timestamps
    end
    
    add_index :products, [:account_id, :slug], unique: true
    add_index :products, :sku
    add_index :products, :product_type
    add_index :products, :status
  end
end