class AddStoreSeoFieldsToAccounts < ActiveRecord::Migration[8.0]
  def change
    add_column :accounts, :store_meta_title, :string
    add_column :accounts, :store_meta_description, :text
    add_column :accounts, :store_meta_keywords, :text
  end
end