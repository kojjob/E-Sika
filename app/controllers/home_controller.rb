class HomeController < ApplicationController
  def index
    # Set specific meta tags for the home page
    @page_title = 'Welcome to E-Sika'
    @page_description = 'E-Sika is a sophisticated e-commerce platform supporting physical products, digital downloads, services, and affiliate marketing.'
    @page_keywords = 'e-commerce, online store, digital products, services, affiliate marketing'
  end
end