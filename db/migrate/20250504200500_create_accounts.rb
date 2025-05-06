class CreateAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :accounts do |t|
      t.string :name, null: false
      t.string :subdomain, null: false
      t.string :domain
      t.boolean :active, default: true
      
      t.timestamps
    end
    
    add_index :accounts, :subdomain, unique: true
    add_index :accounts, :domain, unique: true, where: "domain IS NOT NULL"
  end
end