class Accounts::SessionsController < Devise::SessionsController
  layout 'devise'
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  def new
    super
  end

  # POST /resource/sign_in
  def create
    super do |account|
      # Set the current account in the session
      session[:current_account_id] = account.id if account.persisted?
    end
  end

  # DELETE /resource/sign_out
  def destroy
    super do
      # Clear the current account from the session
      session[:current_account_id] = nil
    end
  end

  protected

  # Redirect to admin dashboard after sign in
  def after_sign_in_path_for(resource)
    admin_dashboard_index_path
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
