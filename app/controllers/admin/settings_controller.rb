class Admin::SettingsController < Admin::BaseController
  before_action :set_account

  def index
    # Main settings page
  end

  def seo
    # View for SEO settings
  end

  def update_seo
    if @account.update(seo_params)
      redirect_to admin_settings_seo_path, notice: "SEO settings have been updated successfully"
    else
      render :seo, status: :unprocessable_entity
    end
  end

  private

  def set_account
    @account = current_account
  end

  def seo_params
    params.require(:account).permit(
      :google_site_verification,
      :ga4_measurement_id,
      :gtm_container_id,
      :facebook_pixel_id,
      :store_meta_title,
      :store_meta_description,
      :store_meta_keywords
    )
  end
end