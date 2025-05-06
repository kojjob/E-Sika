class Accounts::RegistrationsController < Devise::RegistrationsController
  layout 'devise'
  before_action :configure_sign_up_params, only: [:create]
  before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
    super
  end

  # POST /resource
  def create
    # Check if terms checkbox is checked
    unless params[:terms] == "on"
      build_resource(sign_up_params)
      resource.errors.add(:base, "You must agree to the Terms and Privacy Policy")
      respond_with_navigational(resource) { render :new, status: :unprocessable_entity }
      return
    end

    # Normalize subdomain before validation
    if params[:account] && params[:account][:subdomain].present?
      params[:account][:subdomain] = params[:account][:subdomain].to_s.downcase.gsub(/[^a-z0-9-]/, '').gsub(/^-|-$/, '')
    end

    # Log that we're starting the registration process
    Rails.logger.info "Starting account registration with email: #{params[:account][:email]}"

    # Flag to track if we should render the welcome page
    @show_welcome_page = false

    super do |account|
      if account.persisted?
        # Log successful account creation
        Rails.logger.info "Account created successfully with ID: #{account.id}"

        # Create default storefront
        storefront = account.storefronts.create(
          name: account.name,
          theme: 'default',
          currency: 'USD',
          primary_locale: 'en',
          timezone: 'UTC'
        )

        Rails.logger.info "Storefront created with ID: #{storefront.id}" if storefront.persisted?

        # Set the current account in the session
        session[:current_account_id] = account.id
        Rails.logger.info "Set current_account_id in session to: #{account.id}"

        # Force authentication with Warden
        sign_in(account)
        Rails.logger.info "Signed in account with Warden"

        # Set a flash message to confirm successful registration
        flash[:notice] = "Your store has been created successfully! Welcome to your dashboard."

        # Set flag to show welcome page
        @show_welcome_page = true
      else
        # Log validation errors for debugging
        Rails.logger.info "Account validation failed: #{account.errors.full_messages.join(', ')}"

        # Add more descriptive error messages for common issues
        if account.errors[:email].include?("has already been taken")
          account.errors.delete(:email)
          account.errors.add(:email, "is already registered. Please use a different email address or sign in to your existing account.")
        elsif account.errors[:email].include?("can't be blank")
          account.errors.delete(:email)
          account.errors.add(:email, "is required. Please enter a valid email address.")
        end

        if account.errors[:subdomain].include?("has already been taken")
          account.errors.delete(:subdomain)
          account.errors.add(:subdomain, "is already taken. Please choose a different URL for your store.")
        end

        # Log the parameters for debugging (excluding sensitive data)
        safe_params = params.to_unsafe_h.deep_dup
        if safe_params[:account] && safe_params[:account][:password]
          safe_params[:account][:password] = "[FILTERED]"
          safe_params[:account][:password_confirmation] = "[FILTERED]"
        end
        Rails.logger.info "Registration parameters: #{safe_params.inspect}"
      end
    end

    # If registration was successful, render the welcome page instead of redirecting
    if @show_welcome_page && resource.persisted?
      Rails.logger.info "Rendering welcome page for new account"
      render :welcome
    end
  end

  # GET /resource/edit
  def edit
    super
  end

  # PUT /resource
  def update
    super
  end

  # DELETE /resource
  def destroy
    super
  end

  # GET /resource/cancel
  # Forces the session data which is usually expired after sign
  # in to be expired now. This is useful if the user wants to
  # cancel oauth signing in/up in the middle of the process,
  # removing all OAuth session data.
  def cancel
    super
  end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :subdomain, :domain])
  end

  # If you have extra params to permit, append them to the sanitizer.
  def configure_account_update_params
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :subdomain, :domain])
  end

  # The path used after sign up.
  def after_sign_up_path_for(resource)
    Rails.logger.info "after_sign_up_path_for called, redirecting to admin dashboard"
    admin_dashboard_index_path
  end

  # The path used after sign up for inactive accounts.
  def after_inactive_sign_up_path_for(resource)
    admin_dashboard_index_path
  end

  # The path used after updating an account
  def after_update_path_for(resource)
    admin_dashboard_index_path
  end
end
