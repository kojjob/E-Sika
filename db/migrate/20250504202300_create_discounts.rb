class CreateDiscounts < ActiveRecord::Migration[8.0]
  def change
    create_table :discounts do |t|
      t.references :account, null: false, foreign_key: true
      t.string :code, null: false
      t.string :discount_type, null: false # percentage, fixed_amount, free_shipping
      t.decimal :value, precision: 10, scale: 2 # percentage or amount
      t.decimal :minimum_order_amount, precision: 10, scale: 2
      t.integer :usage_limit
      t.integer :usage_count, default: 0
      t.datetime :starts_at
      t.datetime :ends_at
      t.boolean :active, default: true
      
      t.timestamps
    end
    
    add_index :discounts, [:account_id, :code], unique: true
  end
end