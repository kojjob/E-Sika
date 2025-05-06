class RobotsController < ApplicationController
  layout false
  
  def show
    # Find the account by subdomain
    @account = Account.find_by(subdomain: params[:subdomain])
    
    if @account.nil?
      render plain: "Account not found", status: :not_found
      return
    end
    
    # Set the content type
    response.headers["Content-Type"] = "text/plain"
    
    # Set cache headers
    response.headers["Cache-Control"] = "public, max-age=86400" # 24 hours
    
    # Render the robots.txt
    render :show
  end
end
