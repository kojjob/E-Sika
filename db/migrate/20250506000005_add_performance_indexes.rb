class AddPerformanceIndexes < ActiveRecord::Migration[8.0]
  def change
    # Add indexes for accounts
    add_index :accounts, :email, if_not_exists: true
    add_index :accounts, :subdomain, if_not_exists: true
    add_index :accounts, :domain, if_not_exists: true

    # Add indexes for products
    add_index :products, :account_id, if_not_exists: true
    add_index :products, [:account_id, :status], if_not_exists: true
    add_index :products, [:account_id, :product_type], if_not_exists: true

    # Add indexes for orders
    add_index :orders, :account_id, if_not_exists: true
    add_index :orders, :customer_id, if_not_exists: true
    add_index :orders, [:account_id, :status], if_not_exists: true
    add_index :orders, [:account_id, :created_at], if_not_exists: true

    # Add indexes for customers
    add_index :customers, :account_id, if_not_exists: true
    add_index :customers, :email, if_not_exists: true
    add_index :customers, [:account_id, :email], if_not_exists: true

    # Add indexes for carts
    add_index :carts, :account_id, if_not_exists: true
    add_index :carts, :customer_id, if_not_exists: true
    add_index :carts, :session_id, if_not_exists: true
  end
end
