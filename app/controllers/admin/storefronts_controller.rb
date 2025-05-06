class Admin::StorefrontsController < Admin::BaseController
  before_action :set_storefront, only: [:show, :edit, :update, :customize, :update_theme]

  def index
    @storefronts = current_account.storefronts.order(created_at: :desc)
  end

  def show
  end

  def edit
  end

  def update
    if @storefront.update(storefront_params)
      redirect_to admin_storefront_path(@storefront), notice: 'Storefront was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def customize
    @themes = available_themes
    @current_theme = @storefront.theme
    @theme_settings = @storefront.settings_for('theme_settings', {})
  end

  def update_theme
    theme = params[:theme]

    if theme.present? && available_themes.map { |t| t[:id] }.include?(theme)
      @storefront.update(theme: theme)
    end

    if params[:theme_settings].present?
      @storefront.update_settings('theme_settings', theme_settings_params.to_h)
    end

    redirect_to customize_admin_storefront_path(@storefront), notice: 'Theme was successfully updated.'
  end

  private

  def set_storefront
    @storefront = current_account.storefronts.find(params[:id])
  end

  def storefront_params
    params.require(:storefront).permit(:name, :currency, :primary_locale, :timezone, :active)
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
      :button_style,
      :show_search,
      :show_cart,
      :hero_title,
      :hero_subtitle,
      :hero_cta_text,
      :hero_image_url
    )
  end

  def available_themes
    [
      {
        id: 'default',
        name: 'Default Theme',
        description: 'A clean and modern theme suitable for most stores.',
        thumbnail: 'theme_default.jpg',
        settings: {
          primary_color: '#3B82F6',
          secondary_color: '#1E40AF',
          accent_color: '#EC4899',
          text_color: '#111827',
          background_color: '#FFFFFF',
          font_family: 'Inter, sans-serif',
          header_style: 'standard',
          footer_style: 'standard',
          button_style: 'rounded',
          show_search: true,
          show_cart: true
        }
      },
      {
        id: 'minimalist',
        name: 'Minimalist',
        description: 'A clean, minimalist design with focus on content.',
        thumbnail: 'theme_minimalist.jpg',
        settings: {
          primary_color: '#000000',
          secondary_color: '#4B5563',
          accent_color: '#6B7280',
          text_color: '#000000',
          background_color: '#FFFFFF',
          font_family: 'Helvetica, sans-serif',
          header_style: 'minimal',
          footer_style: 'minimal',
          button_style: 'flat',
          show_search: true,
          show_cart: true
        }
      },
      {
        id: 'bold',
        name: 'Bold & Colorful',
        description: 'A vibrant, eye-catching theme with bold colors and typography.',
        thumbnail: 'theme_bold.jpg',
        settings: {
          primary_color: '#7C3AED',
          secondary_color: '#4F46E5',
          accent_color: '#EC4899',
          text_color: '#111827',
          background_color: '#F9FAFB',
          font_family: 'Poppins, sans-serif',
          header_style: 'prominent',
          footer_style: 'expanded',
          button_style: 'pill',
          show_search: true,
          show_cart: true
        }
      }
    ]
  end
end