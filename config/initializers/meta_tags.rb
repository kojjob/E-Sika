# Initialize meta-tags gem
require 'meta_tags'

# Make sure the MetaTags::Helper module is loaded
MetaTags.configure do |config|
  # Set default meta tags here if needed
  # config.title_limit = 70
  # config.description_limit = 160
  # config.keywords_limit = 255
  # config.keywords_separator = ', '
end
