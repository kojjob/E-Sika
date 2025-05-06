class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :account, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: true
      t.string :order_number, null: false
      t.string :email
      t.string :status, default: 'pending' # pending, paid, fulfilled, refunded, cancelled
      t.string :financial_status, default: 'pending' # pending, authorized, paid, refunded
      t.string :fulfillment_status # nil, fulfilled, partially_fulfilled
      t.decimal :subtotal_price, precision: 10, scale: 2
      t.decimal :total_tax, precision: 10, scale: 2
      t.decimal :total_discounts, precision: 10, scale: 2
      t.decimal :shipping_price, precision: 10, scale: 2
      t.decimal :total_price, precision: 10, scale: 2
      t.string :currency, default: 'USD'
      t.jsonb :shipping_address
      t.jsonb :billing_address
      t.text :notes
      t.string :payment_gateway
      t.string :payment_method
      t.datetime :cancelled_at
      t.text :cancel_reason
      
      t.timestamps
    end
    
    add_index :orders, :order_number, unique: true
    add_index :orders, :status
    add_index :orders, :financial_status
    add_index :orders, :fulfillment_status
  end
end