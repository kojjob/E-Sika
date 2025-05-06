module ImageHelper
  # Generate an image tag with WebP format for better performance
  def seo_image_tag(image, alt_text, options = {})
    return unless image

    # Default options
    default_options = {
      loading: 'lazy',
      width: 800,
      height: 600,
      format: :webp,
      resize_to_limit: [800, 800],
      quality: 85,
      class: 'w-full h-auto'
    }
    
    # Merge options with defaults
    options = default_options.merge(options)
    
    # Extract processing options from options hash
    processing_options = {
      resize_to_limit: options.delete(:resize_to_limit),
      format: options.delete(:format),
      quality: options.delete(:quality)
    }
    
    # Process image with specified options
    if image.respond_to?(:variant)
      processed_image = image.variant(processing_options)
      
      # Generate image tag with SEO attributes
      image_tag processed_image, { 
        alt: alt_text,
        loading: options[:loading],
        width: options[:width],
        height: options[:height],
        class: options[:class]
      }.merge(options.except(:loading, :width, :height, :class))
    else
      # Fallback for non-Active Storage images
      image_tag image, { 
        alt: alt_text,
        loading: options[:loading],
        width: options[:width],
        height: options[:height],
        class: options[:class]
      }.merge(options.except(:loading, :width, :height, :class))
    end
  end
  
  # Generate picture tag with WebP and fallback formats
  def seo_picture_tag(image, alt_text, options = {})
    return unless image
    
    # Default options
    default_options = {
      width: 800,
      height: 600,
      loading: 'lazy',
      class: 'w-full h-auto',
      resize_to_limit: [800, 800],
      quality: 85
    }
    
    # Merge options with defaults
    options = default_options.merge(options)
    
    # Extract processing options
    webp_options = {
      resize_to_limit: options[:resize_to_limit],
      format: :webp,
      quality: options[:quality]
    }
    
    jpeg_options = {
      resize_to_limit: options[:resize_to_limit],
      format: :jpeg,
      quality: options[:quality]
    }
    
    if image.respond_to?(:variant)
      # Process image in both formats
      webp_variant = image.variant(webp_options)
      jpeg_variant = image.variant(jpeg_options)
      
      content_tag :picture do
        concat content_tag(:source, "", srcset: url_for(webp_variant), type: "image/webp")
        concat content_tag(:source, "", srcset: url_for(jpeg_variant), type: "image/jpeg")
        concat image_tag(url_for(jpeg_variant), alt: alt_text, loading: options[:loading], 
                         width: options[:width], height: options[:height], class: options[:class])
      end
    else
      # Fallback for non-Active Storage images
      image_tag image, alt: alt_text, loading: options[:loading], 
                width: options[:width], height: options[:height], class: options[:class]
    end
  end
  
  # Generate responsive image with different sizes
  def seo_responsive_image_tag(image, alt_text, options = {})
    return unless image
    
    # Default options
    default_options = {
      formats: [:webp, :jpeg],
      loading: 'lazy',
      class: 'w-full h-auto',
      sizes: {
        small: { width: 300, height: 225 },
        medium: { width: 600, height: 450 },
        large: { width: 900, height: 675 }
      },
      breakpoints: {
        small: '(max-width: 640px)',
        medium: '(max-width: 1024px)',
        large: '(min-width: 1025px)'
      },
      quality: 85
    }
    
    # Merge options with defaults
    options = default_options.merge(options)
    
    if image.respond_to?(:variant)
      content_tag :picture do
        options[:formats].each do |format|
          options[:sizes].each do |size_name, dimensions|
            variant = image.variant(
              resize_to_limit: [dimensions[:width], dimensions[:height]],
              format: format,
              quality: options[:quality]
            )
            
            concat content_tag(:source, "", 
              srcset: url_for(variant), 
              type: "image/#{format}",
              media: options[:breakpoints][size_name]
            )
          end
        end
        
        # Fallback image (last size, last format)
        last_size = options[:sizes].keys.last
        last_format = options[:formats].last
        dimensions = options[:sizes][last_size]
        
        fallback_variant = image.variant(
          resize_to_limit: [dimensions[:width], dimensions[:height]],
          format: last_format,
          quality: options[:quality]
        )
        
        concat image_tag(
          url_for(fallback_variant), 
          alt: alt_text, 
          loading: options[:loading], 
          width: dimensions[:width], 
          height: dimensions[:height], 
          class: options[:class]
        )
      end
    else
      # Fallback for non-Active Storage images
      image_tag image, alt: alt_text, loading: options[:loading], class: options[:class]
    end
  end
end