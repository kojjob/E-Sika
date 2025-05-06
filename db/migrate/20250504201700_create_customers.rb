class CreateCustomers < ActiveRecord::Migration[8.0]
  def change
    create_table :customers do |t|
      t.references :account, null: false, foreign_key: true
      t.string :email, null: false
      t.string :password_digest
      t.string :first_name
      t.string :last_name
      t.string :phone
      t.boolean :accepts_marketing, default: false
      t.datetime :last_order_at
      t.integer :orders_count, default: 0
      t.decimal :total_spent, precision: 10, scale: 2, default: 0
      
      t.timestamps
    end
    
    add_index :customers, [:account_id, :email], unique: true
  end
end