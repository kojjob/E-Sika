module ProductsHelper
  def format_price(price)
    number_to_currency(price)
  end
  
  def discount_percentage(original_price, sale_price)
    return nil unless original_price.present? && sale_price.present? && original_price > sale_price
    
    discount = ((original_price - sale_price) / original_price) * 100
    number_to_percentage(discount, precision: 0)
  end
  
  def stock_status_badge(product)
    if product.inventory_quantity > 10
      content_tag(:span, class: "inline-flex items-center rounded-md bg-green-50 px-2 py-1 text-xs font-medium text-green-700 ring-1 ring-inset ring-green-600/20") do
        content_tag(:span, "", class: "mr-1 h-2 w-2 rounded-full bg-green-500") + "In Stock"
      end
    elsif product.inventory_quantity > 0
      content_tag(:span, class: "inline-flex items-center rounded-md bg-yellow-50 px-2 py-1 text-xs font-medium text-yellow-700 ring-1 ring-inset ring-yellow-600/20") do
        content_tag(:span, "", class: "mr-1 h-2 w-2 rounded-full bg-yellow-500") + "Low Stock"
      end
    else
      content_tag(:span, class: "inline-flex items-center rounded-md bg-red-50 px-2 py-1 text-xs font-medium text-red-700 ring-1 ring-inset ring-red-600/20") do
        content_tag(:span, "", class: "mr-1 h-2 w-2 rounded-full bg-red-500") + "Out of Stock"
      end
    end
  end
  
  def truncate_description(text)
    ActionView::Base.full_sanitizer.sanitize(text.to_s).truncate(160)
  end
end
