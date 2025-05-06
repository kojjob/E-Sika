class CreateShippingZones < ActiveRecord::Migration[8.0]
  def change
    create_table :shipping_zones do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.jsonb :countries, default: []
      t.jsonb :regions, default: []
      
      t.timestamps
    end
  end
end