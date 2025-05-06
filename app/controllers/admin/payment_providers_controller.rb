class Admin::PaymentProvidersController < Admin::BaseController
  before_action :set_payment_provider, only: [:show, :edit, :update, :destroy]
  
  def index
    @pagy, @payment_providers = pagy(current_account.payment_providers.order(created_at: :desc), items: 20)
  end
  
  def show
  end
  
  def new
    @payment_provider = current_account.payment_providers.new
  end
  
  def create
    @payment_provider = current_account.payment_providers.new(payment_provider_params)
    
    if @payment_provider.save
      redirect_to admin_payment_provider_path(@payment_provider), notice: 'Payment provider was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @payment_provider.update(payment_provider_params)
      redirect_to admin_payment_provider_path(@payment_provider), notice: 'Payment provider was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @payment_provider.destroy
    redirect_to admin_payment_providers_path, notice: 'Payment provider was successfully deleted.'
  end
  
  private
  
  def set_payment_provider
    @payment_provider = current_account.payment_providers.find(params[:id])
  end
  
  def payment_provider_params
    params.require(:payment_provider).permit(
      :name, :provider_type, :active, :test_mode, credentials: {}
    )
  end
end
