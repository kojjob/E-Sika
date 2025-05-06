class Admin::DashboardController < Admin::BaseController
  def index
    @products_count = current_account.products.count
    @orders_count = current_account.orders.count
    @customers_count = current_account.customers.count
    @recent_orders = current_account.orders.order(created_at: :desc).limit(5)
    
    # Calculate revenue metrics
    @total_revenue = current_account.orders.where(financial_status: 'paid').sum(:total_price)
    @revenue_this_month = current_account.orders.where(financial_status: 'paid')
                                        .where('created_at >= ?', Time.current.beginning_of_month)
                                        .sum(:total_price)
  end
end