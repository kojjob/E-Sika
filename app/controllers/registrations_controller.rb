class RegistrationsController < ApplicationController
  before_action :redirect_if_authenticated

  def new
    @user = User.new
  end

  def create
    return if redirect_if_authenticated

    @user = User.new(user_params)

    if @user.save
      session[:user_id] = @user.id
      redirect_to new_account_path, notice: "Account created successfully"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :first_name, :last_name)
  end

  def redirect_if_authenticated
    if user_signed_in?
      if current_account
        redirect_to admin_dashboard_index_path, notice: "You are already signed in."
      else
        redirect_to new_account_path, notice: "Please create your store to continue."
      end
      return true
    end
    false
  end
end