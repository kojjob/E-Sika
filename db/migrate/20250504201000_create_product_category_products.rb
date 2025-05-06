class CreateProductCategoryProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :product_category_products do |t|
      t.references :product_category, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :position, default: 0
      
      t.timestamps
    end
    
    add_index :product_category_products, [:product_category_id, :product_id], unique: true, name: 'index_product_category_products_unique'
  end
end