# Set the host name for URL creation
SitemapGenerator::Sitemap.default_host = "https://example.com"

# Determine the host dynamically for multi-tenant setup
SitemapGenerator::Sitemap.create_index = true

# Store sitemaps in public/sitemaps
SitemapGenerator::Sitemap.public_path = 'public/sitemaps'

# Configure adapter for AWS S3 (if using)
# SitemapGenerator::Sitemap.adapter = SitemapGenerator::S3Adapter.new(
#   aws_access_key_id: ENV['AWS_ACCESS_KEY'],
#   aws_secret_access_key: ENV['AWS_SECRET_KEY'],
#   fog_provider: 'AWS',
#   fog_directory: ENV['S3_BUCKET'],
#   fog_region: ENV['AWS_REGION']
# )

# Generate sitemaps for each account
Account.where(active: true).find_each do |account|
  # Set the host for this account
  host = account.domain.present? ? "https://#{account.domain}" : "https://#{account.subdomain}.example.com"
  
  # Set the name of the sitemap based on the account
  SitemapGenerator::Sitemap.namer = SitemapGenerator::SimpleNamer.new(:sitemap, :zero => "_#{account.subdomain}")
  
  SitemapGenerator::Sitemap.create do
    # Set the host
    default_host host
    
    # Add static pages
    add '/', changefreq: 'daily', priority: 1.0
    add '/about', changefreq: 'monthly'
    add '/contact', changefreq: 'monthly'
    add '/terms', changefreq: 'yearly'
    add '/privacy', changefreq: 'yearly'
    
    # Add product categories
    ProductCategory.where(account_id: account.id).find_each do |category|
      add category_path(category), 
          lastmod: category.updated_at, 
          changefreq: 'weekly', 
          priority: 0.8
    end
    
    # Add products
    Product.active.where(account_id: account.id).find_each do |product|
      add product_path(product), 
          lastmod: product.updated_at, 
          changefreq: 'weekly', 
          priority: 0.8
    end
  end
end

# Create a robots.txt file with references to all sitemaps
File.open("#{Rails.root}/public/robots.txt", "w") do |file|
  file.puts "User-agent: *"
  file.puts "Disallow: /admin/"
  file.puts "Disallow: /checkout/"
  file.puts "Disallow: /cart/"
  file.puts "Disallow: /*?*" # Disallow all URL parameters
  
  # Add sitemaps
  Account.where(active: true).find_each do |account|
    host = account.domain.present? ? "https://#{account.domain}" : "https://#{account.subdomain}.example.com"
    file.puts "Sitemap: #{host}/sitemaps/sitemap_#{account.subdomain}.xml.gz"
  end
end