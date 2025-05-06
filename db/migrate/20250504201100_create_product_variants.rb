class CreateProductVariants < ActiveRecord::Migration[8.0]
  def change
    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string :name
      t.string :sku
      t.string :barcode
      t.decimal :price, precision: 10, scale: 2
      t.decimal :compare_at_price, precision: 10, scale: 2
      t.boolean :taxable, default: true
      t.decimal :weight, precision: 8, scale: 2
      t.integer :inventory_quantity, default: 0
      t.string :inventory_policy, default: 'deny' # deny, continue
      t.boolean :requires_shipping, default: true
      
      t.timestamps
    end
    
    add_index :product_variants, :sku
  end
end