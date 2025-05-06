module SeoHelper
  # Generate a standard, SEO-friendly title string
  def seo_title(title = nil, store_name = nil)
    # Get theme settings
    theme_settings = @storefront&.settings_for('theme_settings', {}) || {}

    # Use title suffix from theme settings if available
    title_suffix = theme_settings['seo_title_suffix']

    if title.present?
      if title_suffix.present?
        "#{title} #{title_suffix}"
      else
        store_name ||= @storefront&.name || current_account&.name || 'E-Sika'
        "#{title} | #{store_name}"
      end
    else
      store_name ||= @storefront&.name || current_account&.name || 'E-Sika'
      store_name
    end
  end

  # Truncate description to SEO-friendly length
  def seo_description(description)
    return nil if description.blank?

    # Strip HTML tags and trim to 160 characters
    ActionView::Base.full_sanitizer.sanitize(description.to_s).truncate(160)
  end

  # Generate OpenGraph image tag with fallback
  def og_image_url(image_url = nil)
    # Get theme settings
    theme_settings = @storefront&.settings_for('theme_settings', {}) || {}

    # Use social image from theme settings if available
    social_image = theme_settings['seo_social_image_url']

    if image_url.present?
      image_url
    elsif social_image.present?
      social_image
    else
      ActionController::Base.helpers.asset_path('default-og-image.jpg')
    end
  end

  # Generate a canonical URL for the current page
  def canonical_url(custom_url = nil)
    if custom_url.present?
      custom_url
    elsif current_account.present?
      host = current_account.domain.present? ? current_account.domain : "#{current_account.subdomain}.#{ENV['BASE_DOMAIN'] || 'example.com'}"
      "#{request.protocol}#{host}#{request.path}"
    else
      "#{request.protocol}#{request.host}#{request.path}"
    end
  end

  # Setup standard meta tags for a page
  def setup_meta_tags(options = {})
    # Get theme settings
    theme_settings = @storefront&.settings_for('theme_settings', {}) || {}

    # Get account-specific defaults
    if @storefront.present?
      defaults = {
        site: @storefront.name,
        title: options[:title] || @page_title || @storefront.name,
        description: options[:description] || @page_description || theme_settings['seo_meta_description'],
        keywords: options[:keywords] || theme_settings['seo_meta_keywords']
      }
    elsif current_account.present?
      defaults = {
        site: current_account.name,
        title: current_account.store_meta_title,
        description: current_account.store_meta_description,
        keywords: current_account.store_meta_keywords
      }
    else
      # System-wide defaults
      defaults = {
        site: 'E-Sika',
        title: 'Multi-selling E-commerce Platform',
        description: 'E-Sika is a sophisticated e-commerce platform supporting multiple selling models.',
        keywords: 'e-commerce, online store, digital products'
      }
    end

    # Merge with provided options, with options taking precedence
    set_meta_tags defaults.merge(options)
  end

  # Setup product-specific meta tags
  def setup_product_meta_tags(product)
    setup_meta_tags(
      title: product.seo_title,
      description: product.seo_description,
      keywords: product.seo_keywords,
      canonical: canonical_url(product_url(product)),
      og: {
        title: product.name,
        description: product.seo_description,
        image: og_image_url(product.primary_image_url),
        url: product_url(product),
        type: 'product'
      },
      twitter: {
        card: 'summary_large_image',
        title: product.name,
        description: product.seo_description,
        image: og_image_url(product.primary_image_url)
      }
    )

    # Set canonical URL
    content_for :canonical_url, canonical_url(product_url(product))

    # Add product structured data
    content_for :structured_data, product_schema(product)
  end

  # Setup category-specific meta tags
  def setup_category_meta_tags(category)
    setup_meta_tags(
      title: category.seo_title,
      description: category.seo_description,
      keywords: category.seo_keywords,
      canonical: canonical_url(category_url(category)),
      og: {
        title: category.name,
        description: category.seo_description,
        url: category_url(category),
        type: 'website'
      }
    )

    # Set canonical URL
    content_for :canonical_url, canonical_url(category_url(category))
  end

  # Generate structured data for breadcrumbs
  def breadcrumbs_structured_data(breadcrumbs)
    items = breadcrumbs.map.with_index do |(name, url), index|
      {
        "@type": "ListItem",
        "position": index + 1,
        "name": name,
        "item": url
      }
    end

    {
      "@context": "https://schema.org",
      "@type": "BreadcrumbList",
      "itemListElement": items
    }.to_json.html_safe
  end

  # Generate JSON-LD structured data for the organization
  def organization_schema
    return unless @storefront.present?

    theme_settings = @storefront.settings_for('theme_settings', {})
    logo_url = theme_settings['logo_url']

    data = {
      '@context': 'https://schema.org',
      '@type': 'Organization',
      'name': @storefront.name,
      'url': request.original_url.split('?').first
    }

    # Add logo if available
    data[:logo] = logo_url if logo_url.present?

    # Add social links if available
    social_links = []
    social_links << theme_settings['social_facebook'] if theme_settings['social_facebook'].present?
    social_links << theme_settings['social_twitter'] if theme_settings['social_twitter'].present?
    social_links << theme_settings['social_instagram'] if theme_settings['social_instagram'].present?

    data[:sameAs] = social_links if social_links.any?

    content_tag(:script, data.to_json.html_safe, type: 'application/ld+json')
  end

  # Generate JSON-LD structured data for a product
  def product_schema(product)
    return unless product.present? && @storefront.present?

    data = {
      '@context': 'https://schema.org',
      '@type': 'Product',
      'name': product.name,
      'description': ActionView::Base.full_sanitizer.sanitize(product.description.to_s),
      'sku': product.sku,
      'brand': {
        '@type': 'Brand',
        'name': @storefront.name
      }
    }

    # Add image if available
    if product.primary_image && product.primary_image.image.attached?
      data[:image] = url_for(product.primary_image.image)
    end

    # Add offers
    data[:offers] = {
      '@type': 'Offer',
      'url': request.original_url.split('?').first,
      'price': product.price.to_f,
      'priceCurrency': @storefront.currency || 'USD',
      'availability': product.inventory_quantity && product.inventory_quantity > 0 ? 'https://schema.org/InStock' : 'https://schema.org/OutOfStock'
    }

    # Add categories
    if product.product_categories.any?
      data[:category] = product.product_categories.map(&:name).join(', ')
    end

    content_tag(:script, data.to_json.html_safe, type: 'application/ld+json')
  end
end