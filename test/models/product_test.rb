require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "product belongs to account" do
    product = products(:one)
    assert_equal accounts(:one), product.account
  end
  
  test "can access products through account" do
    account = accounts(:one)
    assert_includes account.products, products(:one)
  end
  
  test "multi-tenancy scopes products to current account" do
    with_tenant(accounts(:one)) do
      assert_equal 2, Product.count
      assert_includes Product.all, products(:one)
      assert_includes Product.all, products(:two)
      assert_not_includes Product.all, products(:three)
    end
    
    with_tenant(accounts(:two)) do
      assert_equal 1, Product.count
      assert_includes Product.all, products(:three)
      assert_not_includes Product.all, products(:one)
      assert_not_includes Product.all, products(:two)
    end
  end
  
  test "soft delete with discard" do
    product = products(:one)
    
    # Before discard, kept scope includes the product
    assert_includes Product.kept, product
    
    # After discard, kept scope doesn't include the product
    product.discard
    product.reload
    assert_not_includes Product.kept, product
    
    # Should be accessible through with_discarded
    assert_includes Product.with_discarded.where(id: product.id), product
    
    # Product should be discarded
    assert product.discarded?
    
    # Can be restored
    product.undiscard
    product.reload
    assert_not product.discarded?
    assert_includes Product.kept, product
  end
end