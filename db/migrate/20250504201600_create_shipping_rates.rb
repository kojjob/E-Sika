class CreateShippingRates < ActiveRecord::Migration[8.0]
  def change
    create_table :shipping_rates do |t|
      t.references :shipping_zone, null: false, foreign_key: true
      t.string :name, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :min_order_amount, precision: 10, scale: 2
      t.decimal :max_order_amount, precision: 10, scale: 2
      t.decimal :free_shipping_threshold, precision: 10, scale: 2
      
      t.timestamps
    end
  end
end