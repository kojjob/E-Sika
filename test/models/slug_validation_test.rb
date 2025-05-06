require "test_helper"

class SlugValidationTest < ActiveSupport::TestCase
  test "validation_for_slug_in_different_tenants" do
    # Create a unique slug for this test
    test_slug = "test-slug-#{Time.now.to_i}"
    
    # Create a product with a unique slug in account1
    account1 = accounts(:one)
    account2 = accounts(:two)
    
    ActsAsTenant.without_tenant do
      # Create first product with test slug in account1
      p1 = account1.products.create!(name: "Test Product 1", slug: test_slug, price: 9.99, product_type: "physical")
      assert_equal test_slug, p1.slug, "Slug should be set to our test slug"
      
      # Should fail to create another with same slug in account1
      p2 = account1.products.new(name: "Test Product 2", slug: test_slug, price: 19.99, product_type: "physical")
      assert_not p2.valid?, "Product with duplicate slug in same account should not be valid"
      assert_includes p2.errors[:slug], "has already been taken"
      
      # Should succeed to create with same slug in account2
      p3 = account2.products.create!(name: "Test Product 3", slug: test_slug, price: 29.99, product_type: "physical")
      assert_equal test_slug, p3.slug, "Slug in second account should be set to our test slug"
      
      # Verify we have two products with same slug in different accounts
      same_slug_products = Product.where(slug: test_slug).order(:id)
      assert_equal 2, same_slug_products.count, "Should have 2 products with the same slug across accounts"
      assert_equal 2, same_slug_products.map(&:account_id).uniq.count, "The products should be in different accounts"
    end
  end
end