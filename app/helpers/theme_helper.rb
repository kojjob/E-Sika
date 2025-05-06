module ThemeHelper
  # Darken a hex color by a percentage
  def darken_color(hex_color, amount = 20)
    # Remove the # if present
    hex_color = hex_color.gsub('#', '')
    
    # Convert to RGB
    rgb = hex_color.scan(/../).map { |color| color.to_i(16) }
    
    # Darken each component
    rgb.map! do |color|
      [0, (color * (100 - amount) / 100).round].max
    end
    
    # Convert back to hex
    "##{rgb.map { |color| color.to_s(16).rjust(2, '0') }.join}"
  end
  
  # Lighten a hex color by a percentage
  def lighten_color(hex_color, amount = 20)
    # Remove the # if present
    hex_color = hex_color.gsub('#', '')
    
    # Convert to RGB
    rgb = hex_color.scan(/../).map { |color| color.to_i(16) }
    
    # Lighten each component
    rgb.map! do |color|
      [255, (color * (100 + amount) / 100).round].min
    end
    
    # Convert back to hex
    "##{rgb.map { |color| color.to_s(16).rjust(2, '0') }.join}"
  end
end
