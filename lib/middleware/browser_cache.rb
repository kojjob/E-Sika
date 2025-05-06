module Middleware
  class BrowserCache
    def initialize(app)
      @app = app
    end

    def call(env)
      status, headers, response = @app.call(env)
      
      # Skip if headers already set or for non-GET/HEAD requests
      return [status, headers, response] unless should_apply_cache_headers?(env, headers)
      
      # Apply cache headers based on file type
      path = env['PATH_INFO']
      
      if cacheable_asset?(path)
        # Long cache for assets with fingerprints
        headers['Cache-Control'] = 'public, max-age=31536000, immutable'
        headers['Expires'] = 1.year.from_now.httpdate
      elsif static_page?(path)
        # Medium cache for static pages
        headers['Cache-Control'] = 'public, max-age=86400, must-revalidate'
        headers['Expires'] = 1.day.from_now.httpdate
      else
        # Short cache for dynamic content
        headers['Cache-Control'] = 'public, max-age=60, must-revalidate'
        headers['Expires'] = 1.minute.from_now.httpdate
      end
      
      [status, headers, response]
    end
    
    private
    
    def should_apply_cache_headers?(env, headers)
      # Only apply to GET/HEAD requests
      return false unless ['GET', 'HEAD'].include?(env['REQUEST_METHOD'])
      
      # Skip if Cache-Control already set
      return false if headers['Cache-Control'].present?
      
      # Skip for admin pages
      return false if env['PATH_INFO'].start_with?('/admin')
      
      true
    end
    
    def cacheable_asset?(path)
      # Check if the path is a fingerprinted asset
      path.match?(/\.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|otf|eot)(\?[a-zA-Z0-9]+)?$/)
    end
    
    def static_page?(path)
      # Pages that change infrequently
      ['/about', '/contact', '/terms', '/privacy'].include?(path)
    end
  end
end
