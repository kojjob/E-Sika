class AddSeoFieldsToProductCategories < ActiveRecord::Migration[8.0]
  def change
    add_column :product_categories, :meta_title, :string
    add_column :product_categories, :meta_description, :text
    add_column :product_categories, :meta_keywords, :text
    add_column :product_categories, :seo_slug, :string
    
    add_index :product_categories, [:account_id, :seo_slug], unique: true, name: 'index_product_categories_on_account_id_and_seo_slug'
  end
end