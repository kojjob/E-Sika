class Accounts::SubdomainsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:check]
  
  def check
    subdomain = params[:subdomain].to_s.downcase
    
    # Validate format
    if subdomain.blank?
      return render json: { available: false, message: "Subdomain cannot be blank" }
    end
    
    if subdomain.length < 3
      return render json: { available: false, message: "Subdomain must be at least 3 characters long" }
    end
    
    if subdomain.match?(/[^a-z0-9-]/)
      return render json: { available: false, message: "Subdomain can only contain lowercase letters, numbers, and hyphens" }
    end
    
    if subdomain.start_with?('-') || subdomain.end_with?('-')
      return render json: { available: false, message: "Subdomain cannot start or end with a hyphen" }
    end
    
    # Check if subdomain is reserved
    reserved_subdomains = %w[www admin api mail app blog dashboard help support billing account accounts user users customer customers]
    if reserved_subdomains.include?(subdomain)
      return render json: { available: false, message: "This subdomain is reserved and not available" }
    end
    
    # Check if subdomain is already taken
    if Account.exists?(subdomain: subdomain)
      return render json: { available: false, message: "This subdomain is already taken" }
    end
    
    # Subdomain is available
    render json: { available: true, message: "This subdomain is available" }
  end
end
