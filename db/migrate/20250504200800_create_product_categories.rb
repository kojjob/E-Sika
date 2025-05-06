class CreateProductCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :product_categories do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.string :slug, null: false
      t.integer :position, default: 0
      
      t.timestamps
    end
    
    add_index :product_categories, [:account_id, :slug], unique: true
  end
end