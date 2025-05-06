module JavascriptHelper
  # Add defer attribute to all script tags
  def defer_scripts
    content_for :head do
      javascript_tag <<-JS
        document.addEventListener('DOMContentLoaded', function() {
          var scripts = document.querySelectorAll('script[src]');
          scripts.forEach(function(script) {
            script.setAttribute('defer', 'defer');
          });
        });
      JS
    end
  end
end
