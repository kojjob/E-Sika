class CreatePaymentProviders < ActiveRecord::Migration[8.0]
  def change
    create_table :payment_providers do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.string :provider_type, null: false # stripe, paypal, etc.
      t.jsonb :credentials, default: {}
      t.boolean :active, default: true
      t.boolean :test_mode, default: true
      
      t.timestamps
    end
  end
end