module ApplicationHelper
  # Include Pagy frontend helpers
  include Pagy::Frontend

  # Meta tags helper methods
  def meta_tag(tag, text)
    content_for :"meta_#{tag}", text
  end

  def yield_meta_tag(tag, default_text = '')
    content_for?(:"meta_#{tag}") ? content_for(:"meta_#{tag}") : default_text
  end

  # Setup standard meta tags for a page
  def setup_meta_tags(options = {})
    # Get account-specific defaults
    if current_account.present?
      defaults = {
        site: current_account.name,
        title: current_account.try(:store_meta_title) || current_account.name,
        description: current_account.try(:store_meta_description) || "Shop at #{current_account.name}",
        keywords: current_account.try(:store_meta_keywords) || "e-commerce, #{current_account.name}"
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
    options.reverse_merge!(defaults)

    # Set meta tags
    title options[:title]
    description options[:description]
    keywords options[:keywords]
  end

  # Optimized image tag with lazy loading and responsive attributes
  def optimized_image_tag(source, options = {})
    options[:loading] ||= 'lazy'
    options[:class] ||= ''
    options[:class] += ' optimized-image'

    if options[:responsive]
      options[:srcset] ||= generate_srcset(source)
      options[:sizes] ||= '(max-width: 768px) 100vw, 50vw'
      options.delete(:responsive)
    end

    image_tag(source, options)
  end

  # Add HTTP/2 server push for critical assets
  def http2_push_critical_assets
    return unless request.env['HTTP_VERSION'] == 'HTTP/2'

    # Add Link headers for critical assets
    response.headers['Link'] ||= ''

    # Push critical CSS
    css_link = "</assets/app.css>; rel=preload; as=style"
    response.headers['Link'] += css_link unless response.headers['Link'].include?(css_link)

    # Push critical JS
    js_link = "</assets/application.js>; rel=preload; as=script"
    response.headers['Link'] += ", #{js_link}" unless response.headers['Link'].include?(js_link)

    # Push critical fonts (if any)
    # font_link = "</fonts/your-font.woff2>; rel=preload; as=font; crossorigin"
    # response.headers['Link'] += ", #{font_link}" unless response.headers['Link'].include?(font_link)
  end

  private

  def generate_srcset(source)
    # Generate srcset for responsive images
    # This is a simplified version - in production, you'd use a proper image processing service
    ext = File.extname(source)
    base = source.chomp(ext)

    {
      "#{base}-small#{ext} 480w" => "#{base}-small#{ext}",
      "#{base}-medium#{ext} 768w" => "#{base}-medium#{ext}",
      "#{base}-large#{ext} 1200w" => "#{base}-large#{ext}"
    }.map { |k, v| k }.join(', ')
  end
end
