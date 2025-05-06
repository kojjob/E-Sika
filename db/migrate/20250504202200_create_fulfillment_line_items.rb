class CreateFulfillmentLineItems < ActiveRecord::Migration[8.0]
  def change
    create_table :fulfillment_line_items do |t|
      t.references :fulfillment, null: false, foreign_key: true
      t.references :order_line_item, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 1
      
      t.timestamps
    end
  end
end