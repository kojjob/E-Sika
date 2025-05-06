require "test_helper"

class TenantTest < ActiveSupport::TestCase
  test "acts_as_tenant scopes queries to current tenant" do
    account1 = accounts(:one)
    account2 = accounts(:two)
    
    # Count initial products to better manage expectations
    initial_total = ActsAsTenant.without_tenant { Product.count }
    
    # With account1 as tenant
    ActsAsTenant.with_tenant(account1) do
      initial_account1_count = Product.count
      assert_equal 2, initial_account1_count
      assert_equal 0, account1.products.where(name: "Product Three").count
      
      # Create a product for account1
      product = Product.create!(name: "New Product", slug: "new-product", price: 39.99, product_type: "physical")
      assert_equal account1.id, product.account_id
      assert_equal initial_account1_count + 1, Product.count
    end
    
    # With account2 as tenant
    ActsAsTenant.with_tenant(account2) do
      initial_account2_count = Product.count
      assert_equal 1, initial_account2_count
      assert_equal 0, Product.where(name: "Product One").count
      assert_equal 0, Product.where(name: "New Product").count
      
      # Create a product for account2
      product = Product.create!(name: "Account 2 Product", slug: "account-2-product", price: 49.99, product_type: "physical")
      assert_equal account2.id, product.account_id
      assert_equal initial_account2_count + 1, Product.count
    end
    
    # Without tenant set - should be initial count + 2 new products
    ActsAsTenant.without_tenant do
      assert_equal initial_total + 2, Product.count
    end
  end
  
  test "multi_tenant_scoped_validation_allows_same_slug_in_different_accounts" do
    account1 = accounts(:one)
    account2 = accounts(:two)
    
    # Create a unique slug for this test
    test_slug = "unique-test-slug-#{Time.now.to_i}"
    
    # Create a product with the test slug in account1
    ActsAsTenant.with_tenant(account1) do
      product = Product.create!(name: "Test Product 1", slug: test_slug, price: 9.99, product_type: "physical")
      assert_equal test_slug, product.slug, "Slug should be our test slug"
    end
    
    # Create a product with the same slug in account2 - should succeed
    ActsAsTenant.with_tenant(account2) do
      product = Product.create!(name: "Test Product 2", slug: test_slug, price: 9.99, product_type: "physical")
      assert_equal test_slug, product.slug, "Slug in second account should be our test slug"
    end
    
    # Try to create another product with the same slug in account1 - should fail
    ActsAsTenant.with_tenant(account1) do
      product = Product.new(name: "Duplicate Product", slug: test_slug, price: 9.99, product_type: "physical")
      assert_not product.valid?, "Product with duplicate slug should not be valid"
      assert_includes product.errors[:slug], "has already been taken"
    end
  end
end