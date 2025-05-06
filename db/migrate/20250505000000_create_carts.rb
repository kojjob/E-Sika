class CreateCarts < ActiveRecord::Migration[8.0]
  def change
    create_table :carts do |t|
      t.references :account, null: false, foreign_key: true
      t.references :customer, foreign_key: true
      t.references :discount, foreign_key: true
      t.string :session_id
      t.text :notes
      
      t.timestamps
    end
    
    add_index :carts, :session_id
  end
end