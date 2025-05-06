class Admin::ProfilesController < Admin::BaseController
  before_action :set_account
  
  def show
    # Show profile information
  end
  
  def edit
    # Edit profile information
  end
  
  def update
    if @account.update(profile_params)
      redirect_to admin_profile_path, notice: "Your profile has been updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  private
  
  def set_account
    @account = current_account
  end
  
  def profile_params
    params.require(:account).permit(
      :name,
      :email,
      :subdomain,
      :domain
    )
  end
end
