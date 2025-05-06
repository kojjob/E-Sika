class LighthouseController < ApplicationController
  # Skip any filters that might affect performance
  skip_before_action :push_critical_assets
  
  # Render a minimal version of the home page for Lighthouse testing
  def index
    # Set minimal meta tags
    @page_title = 'E-Sika - Performance Test'
    @page_description = 'A minimal version of the E-Sika homepage for performance testing'
    @page_keywords = 'e-commerce, performance'
    
    # Render the minimal template
    render layout: 'lighthouse'
  end
end
