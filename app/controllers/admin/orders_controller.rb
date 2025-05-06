class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: [:show, :edit, :update, :destroy]

  def index
    @pagy, @orders = pagy(current_account.orders.includes(:customer).order(created_at: :desc), items: 20)
  end

  def show
  end

  def new
    @order = current_account.orders.new
  end

  def create
    @order = current_account.orders.new(order_params)

    if @order.save
      redirect_to admin_order_path(@order), notice: 'Order was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @order.update(order_params)
      redirect_to admin_order_path(@order), notice: 'Order was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @order.destroy
    redirect_to admin_orders_path, notice: 'Order was successfully deleted.'
  end

  private

  def set_order
    @order = current_account.orders.find(params[:id])
  end

  def order_params
    params.require(:order).permit(
      :customer_id, :email, :status, :financial_status, :fulfillment_status,
      :currency, :notes
    )
  end
end