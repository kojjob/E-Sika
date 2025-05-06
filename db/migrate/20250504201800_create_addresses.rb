class CreateAddresses < ActiveRecord::Migration[8.0]
  def change
    create_table :addresses do |t|
      t.references :customer, null: false, foreign_key: true
      t.string :address_type, default: 'shipping' # shipping, billing
      t.string :first_name
      t.string :last_name
      t.string :company
      t.string :address1, null: false
      t.string :address2
      t.string :city, null: false
      t.string :province
      t.string :country, null: false
      t.string :zip, null: false
      t.string :phone
      t.boolean :default, default: false
      
      t.timestamps
    end
  end
end