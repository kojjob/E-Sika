namespace :sitemap do
  desc "Generate sitemaps for all active accounts"
  task generate: :environment do
    require 'sitemap_generator'
    SitemapGenerator::Interpreter.run
    puts "Sitemaps generated successfully!"
  end
  
  desc "Generate sitemaps and ping search engines"
  task notify: :environment do
    require 'sitemap_generator'
    SitemapGenerator::Interpreter.run
    
    # Ping search engines for each account
    Account.where(active: true).find_each do |account|
      host = account.domain.present? ? "https://#{account.domain}" : "https://#{account.subdomain}.example.com"
      sitemap_url = "#{host}/sitemaps/sitemap_#{account.subdomain}.xml.gz"
      
      SitemapGenerator::Sitemap.ping_search_engines(sitemap_url)
    end
    
    puts "Sitemaps generated and search engines notified!"
  end
  
  desc "Schedule sitemap generation"
  task schedule: :environment do
    # Use whenever gem or similar to schedule the task
    # This is a placeholder for scheduling logic
    puts "To schedule sitemap generation, add this to your config/schedule.rb file:"
    puts "every 1.day, at: '5:00 am' do"
    puts "  rake 'sitemap:notify'"
    puts "end"
  end
end