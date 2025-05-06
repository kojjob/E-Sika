class Admin::ShippingZonesController < Admin::BaseController
  before_action :set_shipping_zone, only: [:show, :edit, :update, :destroy]
  
  def index
    @pagy, @shipping_zones = pagy(current_account.shipping_zones.order(created_at: :desc), items: 20)
  end
  
  def show
  end
  
  def new
    @shipping_zone = current_account.shipping_zones.new
  end
  
  def create
    @shipping_zone = current_account.shipping_zones.new(shipping_zone_params)
    
    if @shipping_zone.save
      redirect_to admin_shipping_zone_path(@shipping_zone), notice: 'Shipping zone was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @shipping_zone.update(shipping_zone_params)
      redirect_to admin_shipping_zone_path(@shipping_zone), notice: 'Shipping zone was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @shipping_zone.destroy
    redirect_to admin_shipping_zones_path, notice: 'Shipping zone was successfully deleted.'
  end
  
  private
  
  def set_shipping_zone
    @shipping_zone = current_account.shipping_zones.find(params[:id])
  end
  
  def shipping_zone_params
    params.require(:shipping_zone).permit(:name, countries: [], regions: [])
  end
end
