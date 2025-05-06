class AddAnalyticsFieldsToAccounts < ActiveRecord::Migration[8.0]
  def change
    add_column :accounts, :gtm_container_id, :string
    add_column :accounts, :ga4_measurement_id, :string
    add_column :accounts, :google_site_verification, :string
    add_column :accounts, :facebook_pixel_id, :string
  end
end