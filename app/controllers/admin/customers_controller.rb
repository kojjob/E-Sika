class Admin::CustomersController < Admin::BaseController
  before_action :set_customer, only: [:show, :edit, :update, :destroy]
  
  def index
    @pagy, @customers = pagy(current_account.customers.order(created_at: :desc), items: 20)
  end
  
  def show
    @pagy, @orders = pagy(@customer.orders.order(created_at: :desc), items: 10)
  end
  
  def new
    @customer = current_account.customers.new
  end
  
  def create
    @customer = current_account.customers.new(customer_params)
    
    if @customer.save
      redirect_to admin_customer_path(@customer), notice: 'Customer was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @customer.update(customer_params)
      redirect_to admin_customer_path(@customer), notice: 'Customer was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @customer.destroy
    redirect_to admin_customers_path, notice: 'Customer was successfully deleted.'
  end
  
  private
  
  def set_customer
    @customer = current_account.customers.find(params[:id])
  end
  
  def customer_params
    params.require(:customer).permit(
      :email, :first_name, :last_name, :phone, :accepts_marketing,
      :notes, :tax_exempt, :tags
    )
  end
end
