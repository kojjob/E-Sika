class Admin::DiscountsController < Admin::BaseController
  before_action :set_discount, only: [:show, :edit, :update, :destroy]
  
  def index
    @pagy, @discounts = pagy(current_account.discounts.order(created_at: :desc), items: 20)
  end
  
  def show
  end
  
  def new
    @discount = current_account.discounts.new
  end
  
  def create
    @discount = current_account.discounts.new(discount_params)
    
    if @discount.save
      redirect_to admin_discount_path(@discount), notice: 'Discount was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @discount.update(discount_params)
      redirect_to admin_discount_path(@discount), notice: 'Discount was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @discount.destroy
    redirect_to admin_discounts_path, notice: 'Discount was successfully deleted.'
  end
  
  private
  
  def set_discount
    @discount = current_account.discounts.find(params[:id])
  end
  
  def discount_params
    params.require(:discount).permit(
      :code, :discount_type, :value, :minimum_order_amount, 
      :usage_limit, :starts_at, :ends_at, :active
    )
  end
end
