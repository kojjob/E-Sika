class CreateStorefronts < ActiveRecord::Migration[8.0]
  def change
    create_table :storefronts do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.string :theme, default: 'default'
      t.jsonb :settings, default: {}
      t.string :currency, default: 'USD'
      t.string :primary_locale, default: 'en'
      t.string :timezone, default: 'UTC'
      t.boolean :active, default: true
      
      t.timestamps
    end
  end
end