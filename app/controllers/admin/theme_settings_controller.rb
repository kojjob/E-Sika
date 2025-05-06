module Admin
  class ThemeSettingsController < Admin::BaseController
    before_action :set_storefront

    def edit
      @theme_settings = @storefront.settings_for('theme_settings', {})
    end

    def update
      @storefront.update_settings('theme_settings', theme_settings_params.to_h)

      if @storefront.save
        redirect_to admin_edit_theme_settings_path, notice: 'Theme settings updated successfully.'
      else
        @theme_settings = @storefront.settings_for('theme_settings', {})
        render :edit
      end
    end

    private

    def set_storefront
      @storefront = current_account.storefronts.first || current_account.storefronts.build(
        name: current_account.name,
        theme: 'default',
        currency: 'USD',
        primary_locale: 'en',
        timezone: 'UTC'
      )
    end

    def theme_settings_params
      params.require(:theme_settings).permit(
        :primary_color,
        :secondary_color,
        :accent_color,
        :text_color,
        :background_color,
        :font_family,
        :header_style,
        :footer_style,
        :hero_style,
        :card_style,
        :hero_title,
        :hero_subtitle,
        :hero_cta_text,
        :hero_cta_url,
        :hero_image_url,
        :logo_url,
        :store_description,
        :show_search,
        :show_cart,
        :show_rating,
        :show_quick_add,
        :seo_title_suffix,
        :seo_meta_description,
        :seo_meta_keywords,
        :seo_social_image_url,
        :mobile_logo_url,
        :mobile_menu_style,
        :mobile_product_columns,
        :mobile_font_size_adjustment,
        :mobile_show_filters_by_default,
        :mobile_sticky_header,
        :social_facebook,
        :social_twitter,
        :social_instagram,
        :social_pinterest,
        :social_youtube,
        :social_tiktok,
        :show_social_sharing
      )
    end
  end
end
