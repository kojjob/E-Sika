# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_05_06_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "account_users", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "user_id", null: false
    t.string "role", default: "member"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "user_id"], name: "index_account_users_on_account_id_and_user_id", unique: true
    t.index ["account_id"], name: "index_account_users_on_account_id"
    t.index ["user_id"], name: "index_account_users_on_user_id"
  end

  create_table "accounts", force: :cascade do |t|
    t.string "name", null: false
    t.string "subdomain", null: false
    t.string "domain"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.string "gtm_container_id"
    t.string "ga4_measurement_id"
    t.string "google_site_verification"
    t.string "facebook_pixel_id"
    t.string "store_meta_title"
    t.text "store_meta_description"
    t.text "store_meta_keywords"
    t.index ["confirmation_token"], name: "index_accounts_on_confirmation_token", unique: true
    t.index ["domain"], name: "index_accounts_on_domain", unique: true, where: "(domain IS NOT NULL)"
    t.index ["email"], name: "index_accounts_on_email", unique: true
    t.index ["reset_password_token"], name: "index_accounts_on_reset_password_token", unique: true
    t.index ["subdomain"], name: "index_accounts_on_subdomain", unique: true
    t.index ["unlock_token"], name: "index_accounts_on_unlock_token", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "addresses", force: :cascade do |t|
    t.bigint "customer_id", null: false
    t.string "address_type", default: "shipping"
    t.string "first_name"
    t.string "last_name"
    t.string "company"
    t.string "address1", null: false
    t.string "address2"
    t.string "city", null: false
    t.string "province"
    t.string "country", null: false
    t.string "zip", null: false
    t.string "phone"
    t.boolean "default", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_addresses_on_customer_id"
  end

  create_table "carts", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "customer_id"
    t.bigint "discount_id"
    t.string "session_id"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_carts_on_account_id"
    t.index ["customer_id"], name: "index_carts_on_customer_id"
    t.index ["discount_id"], name: "index_carts_on_discount_id"
    t.index ["session_id"], name: "index_carts_on_session_id"
  end

  create_table "customers", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "email", null: false
    t.string "password_digest"
    t.string "first_name"
    t.string "last_name"
    t.string "phone"
    t.boolean "accepts_marketing", default: false
    t.datetime "last_order_at"
    t.integer "orders_count", default: 0
    t.decimal "total_spent", precision: 10, scale: 2, default: "0.0"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "discarded_at"
    t.index ["account_id", "email"], name: "index_customers_on_account_id_and_email", unique: true
    t.index ["account_id"], name: "index_customers_on_account_id"
    t.index ["discarded_at"], name: "index_customers_on_discarded_at"
    t.index ["email"], name: "index_customers_on_email"
  end

  create_table "digital_assets", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.string "name", null: false
    t.string "file_type"
    t.integer "file_size"
    t.string "url"
    t.integer "download_limit"
    t.integer "days_accessible"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_digital_assets_on_product_id"
  end

  create_table "discounts", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "code", null: false
    t.string "discount_type", null: false
    t.decimal "value", precision: 10, scale: 2
    t.decimal "minimum_order_amount", precision: 10, scale: 2
    t.integer "usage_limit"
    t.integer "usage_count", default: 0
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "code"], name: "index_discounts_on_account_id_and_code", unique: true
    t.index ["account_id"], name: "index_discounts_on_account_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.string "scope"
    t.datetime "created_at"
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "fulfillment_line_items", force: :cascade do |t|
    t.bigint "fulfillment_id", null: false
    t.bigint "order_line_item_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fulfillment_id"], name: "index_fulfillment_line_items_on_fulfillment_id"
    t.index ["order_line_item_id"], name: "index_fulfillment_line_items_on_order_line_item_id"
  end

  create_table "fulfillments", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.string "status", default: "pending"
    t.string "tracking_company"
    t.string "tracking_number"
    t.string "tracking_url"
    t.datetime "shipped_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_fulfillments_on_order_id"
  end

  create_table "line_items", force: :cascade do |t|
    t.bigint "cart_id", null: false
    t.bigint "product_id", null: false
    t.bigint "product_variant_id"
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "quantity", default: 1, null: false
    t.jsonb "properties", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id"], name: "index_line_items_on_cart_id"
    t.index ["product_id"], name: "index_line_items_on_product_id"
    t.index ["product_variant_id"], name: "index_line_items_on_product_variant_id"
  end

  create_table "order_line_items", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "product_id", null: false
    t.bigint "product_variant_id"
    t.string "title", null: false
    t.string "variant_title"
    t.integer "quantity", default: 1, null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.decimal "compare_at_price", precision: 10, scale: 2
    t.decimal "total_discount", precision: 10, scale: 2, default: "0.0"
    t.string "sku"
    t.boolean "requires_shipping", default: true
    t.boolean "taxable", default: true
    t.decimal "tax_rate", precision: 6, scale: 4
    t.string "fulfillment_status"
    t.string "line_item_type", default: "product"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_line_items_on_order_id"
    t.index ["product_id"], name: "index_order_line_items_on_product_id"
    t.index ["product_variant_id"], name: "index_order_line_items_on_product_variant_id"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "customer_id", null: false
    t.string "order_number", null: false
    t.string "email"
    t.string "status", default: "pending"
    t.string "financial_status", default: "pending"
    t.string "fulfillment_status"
    t.decimal "subtotal_price", precision: 10, scale: 2
    t.decimal "total_tax", precision: 10, scale: 2
    t.decimal "total_discounts", precision: 10, scale: 2
    t.decimal "shipping_price", precision: 10, scale: 2
    t.decimal "total_price", precision: 10, scale: 2
    t.string "currency", default: "USD"
    t.jsonb "shipping_address"
    t.jsonb "billing_address"
    t.text "notes"
    t.string "payment_gateway"
    t.string "payment_method"
    t.datetime "cancelled_at"
    t.text "cancel_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "discarded_at"
    t.index ["account_id", "created_at"], name: "index_orders_on_account_id_and_created_at"
    t.index ["account_id", "status"], name: "index_orders_on_account_id_and_status"
    t.index ["account_id"], name: "index_orders_on_account_id"
    t.index ["customer_id"], name: "index_orders_on_customer_id"
    t.index ["discarded_at"], name: "index_orders_on_discarded_at"
    t.index ["financial_status"], name: "index_orders_on_financial_status"
    t.index ["fulfillment_status"], name: "index_orders_on_fulfillment_status"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["status"], name: "index_orders_on_status"
  end

  create_table "payment_providers", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.string "provider_type", null: false
    t.jsonb "credentials", default: {}
    t.boolean "active", default: true
    t.boolean "test_mode", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_payment_providers_on_account_id"
  end

  create_table "product_categories", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.text "description"
    t.string "slug", null: false
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "discarded_at"
    t.string "meta_title"
    t.text "meta_description"
    t.text "meta_keywords"
    t.string "seo_slug"
    t.index ["account_id", "seo_slug"], name: "index_product_categories_on_account_id_and_seo_slug", unique: true
    t.index ["account_id", "slug"], name: "index_product_categories_on_account_id_and_slug", unique: true
    t.index ["account_id"], name: "index_product_categories_on_account_id"
    t.index ["discarded_at"], name: "index_product_categories_on_discarded_at"
  end

  create_table "product_category_products", force: :cascade do |t|
    t.bigint "product_category_id", null: false
    t.bigint "product_id", null: false
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_category_id", "product_id"], name: "index_product_category_products_unique", unique: true
    t.index ["product_category_id"], name: "index_product_category_products_on_product_category_id"
    t.index ["product_id"], name: "index_product_category_products_on_product_id"
  end

  create_table "product_images", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_product_images_on_account_id"
    t.index ["product_id"], name: "index_product_images_on_product_id"
  end

  create_table "product_variants", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.string "name"
    t.string "sku"
    t.string "barcode"
    t.decimal "price", precision: 10, scale: 2
    t.decimal "compare_at_price", precision: 10, scale: 2
    t.boolean "taxable", default: true
    t.decimal "weight", precision: 8, scale: 2
    t.integer "inventory_quantity", default: 0
    t.string "inventory_policy", default: "deny"
    t.boolean "requires_shipping", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_product_variants_on_product_id"
    t.index ["sku"], name: "index_product_variants_on_sku"
  end

  create_table "products", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.text "description"
    t.string "slug", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.decimal "compare_at_price", precision: 10, scale: 2
    t.string "sku"
    t.string "barcode"
    t.string "status", default: "draft"
    t.string "product_type", default: "physical"
    t.boolean "taxable", default: true
    t.decimal "weight", precision: 8, scale: 2
    t.string "weight_unit", default: "kg"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "discarded_at"
    t.string "meta_title"
    t.text "meta_description"
    t.text "meta_keywords"
    t.string "seo_slug"
    t.index ["account_id", "product_type"], name: "index_products_on_account_id_and_product_type"
    t.index ["account_id", "seo_slug"], name: "index_products_on_account_id_and_seo_slug", unique: true
    t.index ["account_id", "slug"], name: "index_products_on_account_id_and_slug", unique: true
    t.index ["account_id", "status"], name: "index_products_on_account_id_and_status"
    t.index ["account_id"], name: "index_products_on_account_id"
    t.index ["discarded_at"], name: "index_products_on_discarded_at"
    t.index ["product_type"], name: "index_products_on_product_type"
    t.index ["sku"], name: "index_products_on_sku"
    t.index ["status"], name: "index_products_on_status"
  end

  create_table "shipping_rates", force: :cascade do |t|
    t.bigint "shipping_zone_id", null: false
    t.string "name", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.decimal "min_order_amount", precision: 10, scale: 2
    t.decimal "max_order_amount", precision: 10, scale: 2
    t.decimal "free_shipping_threshold", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shipping_zone_id"], name: "index_shipping_rates_on_shipping_zone_id"
  end

  create_table "shipping_zones", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.jsonb "countries", default: []
    t.jsonb "regions", default: []
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_shipping_zones_on_account_id"
  end

  create_table "storefronts", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.string "theme", default: "default"
    t.jsonb "settings", default: {}
    t.string "currency", default: "USD"
    t.string "primary_locale", default: "en"
    t.string "timezone", default: "UTC"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_storefronts_on_account_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "first_name"
    t.string "last_name"
    t.boolean "admin", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "account_users", "accounts"
  add_foreign_key "account_users", "users"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "addresses", "customers"
  add_foreign_key "carts", "accounts"
  add_foreign_key "carts", "customers"
  add_foreign_key "carts", "discounts"
  add_foreign_key "customers", "accounts"
  add_foreign_key "digital_assets", "products"
  add_foreign_key "discounts", "accounts"
  add_foreign_key "fulfillment_line_items", "fulfillments"
  add_foreign_key "fulfillment_line_items", "order_line_items"
  add_foreign_key "fulfillments", "orders"
  add_foreign_key "line_items", "carts"
  add_foreign_key "line_items", "product_variants"
  add_foreign_key "line_items", "products"
  add_foreign_key "order_line_items", "orders"
  add_foreign_key "order_line_items", "product_variants"
  add_foreign_key "order_line_items", "products"
  add_foreign_key "orders", "accounts"
  add_foreign_key "orders", "customers"
  add_foreign_key "payment_providers", "accounts"
  add_foreign_key "product_categories", "accounts"
  add_foreign_key "product_category_products", "product_categories"
  add_foreign_key "product_category_products", "products"
  add_foreign_key "product_images", "accounts"
  add_foreign_key "product_images", "products"
  add_foreign_key "product_variants", "products"
  add_foreign_key "products", "accounts"
  add_foreign_key "shipping_rates", "shipping_zones"
  add_foreign_key "shipping_zones", "accounts"
  add_foreign_key "storefronts", "accounts"
end
