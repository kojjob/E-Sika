class CreateFulfillments < ActiveRecord::Migration[8.0]
  def change
    create_table :fulfillments do |t|
      t.references :order, null: false, foreign_key: true
      t.string :status, default: 'pending' # pending, fulfilled, cancelled
      t.string :tracking_company
      t.string :tracking_number
      t.string :tracking_url
      t.datetime :shipped_at
      t.text :notes
      
      t.timestamps
    end
  end
end