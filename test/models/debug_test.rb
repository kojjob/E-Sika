require "test_helper"

class DebugTest < ActiveSupport::TestCase
  test "debug product fixture data" do
    puts "\nAll Products:"
    ActsAsTenant.without_tenant do
      Product.all.each do |p|
        puts "ID: #{p.id}, Account ID: #{p.account_id}, Name: #{p.name}, Slug: #{p.slug}"
      end
    end
  end
end