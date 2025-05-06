import { Controller } from "@hotwired/stimulus"

/**
 * Controller for the cart counter/icon in the header
 */
export default class extends Controller {
  static targets = ["count"]

  connect() {
    // Listen for cart updates
    document.addEventListener("cart:updated", this.updateCount.bind(this))
  }

  disconnect() {
    document.removeEventListener("cart:updated", this.updateCount.bind(this))
  }

  /**
   * Update the cart count display
   */
  updateCount(event) {
    const count = event.detail.count || 0
    
    if (this.hasCountTarget) {
      if (count > 0) {
        this.countTarget.textContent = count
        this.countTarget.classList.remove('hidden')
      } else {
        this.countTarget.classList.add('hidden')
      }
    }
    
    // Animate the icon to indicate changes
    this.animateIcon()
  }

  /**
   * Animate the cart icon to draw attention to changes
   */
  animateIcon() {
    const icon = this.element.querySelector('svg')
    if (!icon) return
    
    // Add animation classes
    icon.classList.add('text-blue-600')
    icon.classList.add('scale-110')
    icon.style.transition = 'all 0.3s ease'
    
    // Remove animation classes after animation completes
    setTimeout(() => {
      icon.classList.remove('text-blue-600')
      icon.classList.remove('scale-110')
    }, 300)
  }
}