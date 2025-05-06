class AddDiscardedAtToModels < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :discarded_at, :datetime
    add_index :products, :discarded_at
    
    add_column :product_categories, :discarded_at, :datetime
    add_index :product_categories, :discarded_at
    
    add_column :customers, :discarded_at, :datetime
    add_index :customers, :discarded_at
    
    add_column :orders, :discarded_at, :datetime
    add_index :orders, :discarded_at
  end
end