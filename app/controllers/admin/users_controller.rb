class Admin::UsersController < Admin::BaseController
  before_action :authorize_admin!
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  
  def index
    @pagy, @users = pagy(current_account.users.order(created_at: :desc), items: 20)
  end
  
  def show
  end
  
  def new
    @user = User.new
    @account_user = AccountUser.new
  end
  
  def create
    @user = User.find_by(email: user_params[:email])
    
    if @user.nil?
      @user = User.new(user_params)
      unless @user.save
        render :new, status: :unprocessable_entity
        return
      end
    end
    
    @account_user = current_account.account_users.new(
      user: @user,
      role: account_user_params[:role]
    )
    
    if @account_user.save
      redirect_to admin_users_path, notice: 'User was successfully added to the account.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @user.update(user_params)
      @account_user.update(role: account_user_params[:role])
      redirect_to admin_users_path, notice: 'User was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @account_user.destroy
    redirect_to admin_users_path, notice: 'User was successfully removed from the account.'
  end
  
  private
  
  def set_user
    @user = User.find(params[:id])
    @account_user = current_account.account_users.find_by(user: @user)
  end
  
  def user_params
    params.require(:user).permit(:email, :first_name, :last_name, :password, :password_confirmation)
  end
  
  def account_user_params
    params.require(:account_user).permit(:role)
  end
end
