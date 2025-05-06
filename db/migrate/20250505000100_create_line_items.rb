class CreateLineItems < ActiveRecord::Migration[8.0]
  def change
    create_table :line_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :product_variant, foreign_key: true
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :quantity, default: 1, null: false
      t.jsonb :properties, default: {}
      
      t.timestamps
    end
  end
end