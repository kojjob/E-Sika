class CreateOrderLineItems < ActiveRecord::Migration[8.0]
  def change
    create_table :order_line_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :product_variant
      t.string :title, null: false
      t.string :variant_title
      t.integer :quantity, null: false, default: 1
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :compare_at_price, precision: 10, scale: 2
      t.decimal :total_discount, precision: 10, scale: 2, default: 0
      t.string :sku
      t.boolean :requires_shipping, default: true
      t.boolean :taxable, default: true
      t.decimal :tax_rate, precision: 6, scale: 4
      t.string :fulfillment_status # nil, fulfilled, refunded
      t.string :line_item_type, default: 'product' # product, discount, shipping, tax
      
      t.timestamps
    end
    
    add_foreign_key :order_line_items, :product_variants
  end
end