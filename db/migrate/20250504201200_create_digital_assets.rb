class CreateDigitalAssets < ActiveRecord::Migration[8.0]
  def change
    create_table :digital_assets do |t|
      t.references :product, null: false, foreign_key: true
      t.string :name, null: false
      t.string :file_type
      t.integer :file_size
      t.string :url
      t.integer :download_limit
      t.integer :days_accessible
      
      t.timestamps
    end
  end
end