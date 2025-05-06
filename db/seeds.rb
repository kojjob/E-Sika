# First, check if the demo account already exists and delete it if it does
Account.where(subdomain: 'demo').destroy_all

# Create a sample account
account = Account.create!(
  name: 'Demo Store',
  subdomain: 'demo',
  email: 'store@example.com',
  password: 'password',
  password_confirmation: 'password',
  active: true
)

# Remove any existing admin user to avoid conflicts
User.where(email: 'admin@example.com').destroy_all

# Create a sample user
user = User.create!(
  email: 'admin@example.com',
  password: 'password',
  password_confirmation: 'password',
  first_name: 'Admin',
  last_name: 'User',
  admin: true
)

# Associate user with account
AccountUser.create!(
  account: account,
  user: user,
  role: 'owner'
)

# Create a storefront
storefront = account.storefronts.create!(
  name: 'Demo Store',
  theme: 'default',
  currency: 'USD',
  primary_locale: 'en',
  timezone: 'UTC',
  active: true
)

# Create product categories
categories = [
  { name: 'Electronics', description: 'Electronic devices and accessories' },
  { name: 'Clothing', description: 'Apparel and fashion accessories' },
  { name: 'Books', description: 'Physical and digital books' },
  { name: 'Software', description: 'Digital software and applications' },
  { name: 'Courses', description: 'Online educational courses' }
]

category_records = categories.map do |category|
  account.product_categories.create!(category)
end

# Create sample products
products = [
  {
    name: 'Smartphone Pro',
    description: 'A high-end smartphone with advanced features and great camera.',
    price: 999.99,
    compare_at_price: 1099.99,
    product_type: 'physical',
    sku: 'PHONE-001',
    barcode: '123456789',
    status: 'active',
    categories: [category_records[0]]
  },
  {
    name: 'Laptop Ultrabook',
    description: 'Thin and light laptop with powerful performance and long battery life.',
    price: 1299.99,
    compare_at_price: 1499.99,
    product_type: 'physical',
    sku: 'LAPTOP-001',
    barcode: '987654321',
    status: 'active',
    categories: [category_records[0]]
  },
  {
    name: 'Designer T-Shirt',
    description: 'Premium cotton t-shirt with unique design.',
    price: 39.99,
    compare_at_price: 49.99,
    product_type: 'physical',
    sku: 'TSHIRT-001',
    barcode: '456789123',
    status: 'active',
    categories: [category_records[1]]
  },
  {
    name: 'Business Growth E-Book',
    description: 'Digital book with strategies for growing your business.',
    price: 19.99,
    product_type: 'digital',
    sku: 'EBOOK-001',
    status: 'active',
    categories: [category_records[2]]
  },
  {
    name: 'Productivity Software',
    description: 'Software to help you organize your tasks and increase productivity.',
    price: 79.99,
    compare_at_price: 99.99,
    product_type: 'digital',
    sku: 'SOFTWARE-001',
    status: 'active',
    categories: [category_records[3]]
  },
  {
    name: 'Marketing Masterclass',
    description: 'Online course teaching advanced marketing strategies.',
    price: 199.99,
    product_type: 'service',
    sku: 'COURSE-001',
    status: 'active',
    categories: [category_records[4]]
  },
  {
    name: 'Fitness Equipment',
    description: 'Home workout equipment from our trusted partner.',
    price: 299.99,
    product_type: 'affiliate',
    sku: 'AFFILIATE-001',
    status: 'active',
    categories: []
  }
]

product_records = products.map do |product|
  categories = product.delete(:categories) || []
  p = account.products.create!(product)

  categories.each do |category|
    ProductCategoryProduct.create!(product: p, product_category: category)
  end

  # Create digital asset for digital products
  if p.digital?
    p.digital_assets.create!(
      name: "#{p.name} Digital File",
      file_type: 'application/pdf',
      file_size: 1024,
      url: 'https://example.com/sample.pdf',
      download_limit: 5,
      days_accessible: 30
    )
  end

  p
end

# Create shipping zones and rates
shipping_zone = account.shipping_zones.create!(
  name: 'United States',
  countries: ['US'],
  regions: []
)

shipping_zone.shipping_rates.create!(
  name: 'Standard Shipping',
  price: 7.99,
  free_shipping_threshold: 75.00
)

shipping_zone.shipping_rates.create!(
  name: 'Express Shipping',
  price: 19.99
)

# Create a payment provider
account.payment_providers.create!(
  name: 'Stripe',
  provider_type: 'stripe',
  credentials: { public_key: 'pk_test_sample', secret_key: 'sk_test_sample' },
  active: true,
  test_mode: true
)

# Create a discount code
account.discounts.create!(
  code: 'WELCOME20',
  discount_type: 'percentage',
  value: 20,
  minimum_order_amount: 50,
  usage_limit: 100,
  starts_at: Time.current,
  ends_at: Time.current + 30.days,
  active: true
)

# Remove any existing customer to avoid conflicts
Customer.where(email: 'customer@example.com').destroy_all

# Create sample customers
customer = account.customers.create!(
  email: 'customer@example.com',
  password: 'password',
  password_confirmation: 'password',
  first_name: 'John',
  last_name: 'Doe',
  accepts_marketing: true
)

# Add an address for the customer
customer.addresses.create!(
  address_type: 'shipping',
  first_name: 'John',
  last_name: 'Doe',
  address1: '123 Main St',
  city: 'New York',
  province: 'NY',
  country: 'US',
  zip: '10001',
  phone: '555-555-5555',
  default: true
)

# Create a sample order
order = account.orders.create!(
  customer: customer,
  email: customer.email,
  status: 'paid',
  financial_status: 'paid',
  fulfillment_status: nil,
  currency: 'USD',
  shipping_address: customer.addresses.first.to_h,
  billing_address: customer.addresses.first.to_h
)

# Add line items to the order
[product_records[0], product_records[2]].each do |product|
  order.order_line_items.create!(
    product: product,
    product_variant: product.product_variants.first,
    title: product.name,
    variant_title: nil,
    quantity: 1,
    price: product.price,
    sku: product.sku,
    requires_shipping: product.physical?,
    taxable: product.taxable,
    tax_rate: 0.08,
    line_item_type: 'product'
  )
end

# Add shipping line
order.order_line_items.create!(
  product: product_records.first,
  title: 'Standard Shipping',
  quantity: 1,
  price: 7.99,
  line_item_type: 'shipping'
)

puts "Seed data created successfully!"
