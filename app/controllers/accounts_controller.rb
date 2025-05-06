class AccountsController < ApplicationController
  before_action :authenticate_user!

  def new
    # Check if user already has an account
    if current_account
      return redirect_to admin_dashboard_index_path, notice: "You already have a store."
    end

    @account = Account.new
  end

  def create
    # Ensure user is authenticated
    return redirect_to new_session_path, alert: "You need to sign in before creating a store." unless user_signed_in?

    # Check if user already has an account
    if current_account
      return redirect_to admin_dashboard_index_path, notice: "You already have a store."
    end

    # Create a new account with the provided parameters
    @account = Account.new(account_params)

    # Set email and password from the current user to satisfy Devise validations
    @account.email = current_user.email
    @account.password = SecureRandom.hex(16) # Generate a random password that won't be used
    @account.password_confirmation = @account.password # Ensure password confirmation matches

    # We'll let the model's normalize_subdomain callback handle this

    if @account.save
      # Create owner relationship
      @account.account_users.create(user: current_user, role: 'owner')

      # Create default storefront
      @account.storefronts.create(
        name: @account.name,
        theme: 'default',
        currency: 'USD',
        primary_locale: 'en',
        timezone: 'UTC'
      )

      # Set the current account in the session
      session[:current_account_id] = @account.id

      redirect_to admin_dashboard_index_path, notice: "Your store '#{@account.name}' has been created successfully!"
    else
      # Remove email and password errors since they're not relevant for the user
      @account.errors.delete(:email)
      @account.errors.delete(:password)
      @account.errors.delete(:password_confirmation)

      # Add a more helpful error message for subdomain uniqueness
      if @account.errors[:subdomain].include?("has already been taken")
        @account.errors.delete(:subdomain)
        @account.errors.add(:subdomain, "is already taken. Please choose a different subdomain for your store.")
      end

      # Add a more helpful error message for subdomain format
      if @account.errors[:subdomain].any? { |e| e.include?("can only contain") }
        @account.errors.delete(:subdomain)
        @account.errors.add(:subdomain, "can only contain lowercase letters, numbers, and hyphens (no spaces or special characters)")
      end

      render :new, status: :unprocessable_entity
    end
  end

  private

  def account_params
    params.require(:account).permit(:name, :subdomain)
  end
end