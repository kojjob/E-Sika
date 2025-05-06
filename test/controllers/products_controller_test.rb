require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @account = accounts(:one)
    @product = products(:one)
    @user = users(:one)
    
    # Sign in as the user
    post "/sessions", params: { email: @user.email, password: "password" }
    
    # Set the current account
    post "/accounts/switch", params: { account_id: @account.id }
  end
  
  test "should get index" do
    get "/admin/products"
    assert_response :success
    assert_select "h1", "Products"
  end
  
  test "should show product" do
    get "/admin/products/#{@product.slug}"
    assert_response :success
    assert_select "h1", @product.name
  end
  
  test "should get new" do
    get "/admin/products/new"
    assert_response :success
    assert_select "h1", "New Product"
  end
  
  test "should create product" do
    assert_difference("Product.count") do
      post "/admin/products", params: { product: { 
        name: "New Test Product", 
        description: "Test description", 
        price: 29.99, 
        product_type: "physical" 
      }}
    end
    
    assert_redirected_to "/admin/products/new-test-product"
  end
  
  test "should get edit" do
    get "/admin/products/#{@product.slug}/edit"
    assert_response :success
    assert_select "h1", "Edit #{@product.name}"
  end
  
  test "should update product" do
    patch "/admin/products/#{@product.slug}", params: { product: { 
      name: @product.name, 
      description: "Updated description", 
      price: @product.price 
    }}
    
    assert_redirected_to "/admin/products/#{@product.slug}"
    @product.reload
    assert_equal "Updated description", @product.description
  end
  
  test "should destroy product" do
    assert_difference("Product.count", -1) do
      delete "/admin/products/#{@product.slug}"
    end
    
    assert_redirected_to "/admin/products"
  end
end