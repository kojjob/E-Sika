class AddSeoFieldsToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :meta_title, :string
    add_column :products, :meta_description, :text
    add_column :products, :meta_keywords, :text
    add_column :products, :seo_slug, :string
    
    add_index :products, [:account_id, :seo_slug], unique: true
  end
end