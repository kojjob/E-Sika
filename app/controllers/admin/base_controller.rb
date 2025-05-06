class Admin::BaseController < ApplicationController
  before_action :authenticate_account!
  before_action :require_account!
  layout 'admin'

  # Additional admin-specific methods can be added here
  def authorize_admin!
    # For account-based authentication, the account is always an admin of itself
    unless current_user.admin_for?(current_account)
      redirect_to admin_dashboard_index_path, alert: "You don't have permission to access that page."
    end
  end
end