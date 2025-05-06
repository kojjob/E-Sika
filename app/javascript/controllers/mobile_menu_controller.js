import { Controller } from "@hotwired/stimulus"

/**
 * Mobile menu controller for handling mobile navigation
 * 
 * Example usage:
 * ```html
 * <button data-controller="mobile-menu" data-action="mobile-menu#toggle">
 *   Toggle Menu
 * </button>
 * <div data-mobile-menu-target="menu" class="hidden">
 *   <!-- Menu content -->
 * </div>
 * ```
 */
export default class extends Controller {
  static targets = ["menu", "openIcon", "closeIcon"]
  static values = {
    open: { type: Boolean, default: false },
    disableScroll: { type: Boolean, default: true }
  }

  connect() {
    // Initialize state
    this.openValue = false
    
    // Bind methods
    this.handleEscKey = this.handleEscKey.bind(this)
    
    // Add event listeners
    document.addEventListener("keydown", this.handleEscKey)
  }

  disconnect() {
    // Remove event listeners
    document.removeEventListener("keydown", this.handleEscKey)
    
    // Re-enable scrolling if it was disabled
    if (this.disableScrollValue && this.openValue) {
      this.enableScrolling()
    }
  }

  /**
   * Toggle the mobile menu
   */
  toggle(event) {
    event.preventDefault()
    
    if (this.openValue) {
      this.close()
    } else {
      this.open()
    }
  }

  /**
   * Open the mobile menu
   */
  open() {
    if (!this.hasMenuTarget) return
    
    // Show the menu with animation
    this.menuTarget.classList.remove("hidden")
    
    // Add animation classes
    this.menuTarget.classList.add("mobile-menu-enter")
    
    // Toggle icons if they exist
    if (this.hasOpenIconTarget) {
      this.openIconTarget.classList.add("hidden")
    }
    
    if (this.hasCloseIconTarget) {
      this.closeIconTarget.classList.remove("hidden")
    }
    
    // Disable scrolling on body if option is enabled
    if (this.disableScrollValue) {
      this.disableScrolling()
    }
    
    // Update state
    this.openValue = true
  }

  /**
   * Close the mobile menu
   */
  close() {
    if (!this.hasMenuTarget || !this.openValue) return
    
    // Add exit animation
    this.menuTarget.classList.add("mobile-menu-leave")
    
    // Hide after animation
    setTimeout(() => {
      this.menuTarget.classList.add("hidden")
      this.menuTarget.classList.remove("mobile-menu-enter", "mobile-menu-leave")
    }, 300)
    
    // Toggle icons if they exist
    if (this.hasOpenIconTarget) {
      this.openIconTarget.classList.remove("hidden")
    }
    
    if (this.hasCloseIconTarget) {
      this.closeIconTarget.classList.add("hidden")
    }
    
    // Re-enable scrolling if it was disabled
    if (this.disableScrollValue) {
      this.enableScrolling()
    }
    
    // Update state
    this.openValue = false
  }

  /**
   * Handle escape key press to close menu
   */
  handleEscKey(event) {
    if (event.key === "Escape" && this.openValue) {
      this.close()
    }
  }

  /**
   * Disable scrolling on the body
   */
  disableScrolling() {
    // Store the current scroll position
    this.scrollPosition = window.pageYOffset || document.documentElement.scrollTop
    
    // Add styles to prevent scrolling
    document.body.style.overflow = "hidden"
    document.body.style.position = "fixed"
    document.body.style.top = `-${this.scrollPosition}px`
    document.body.style.width = "100%"
  }

  /**
   * Enable scrolling on the body
   */
  enableScrolling() {
    // Remove styles that prevent scrolling
    document.body.style.removeProperty("overflow")
    document.body.style.removeProperty("position")
    document.body.style.removeProperty("top")
    document.body.style.removeProperty("width")
    
    // Restore scroll position
    window.scrollTo(0, this.scrollPosition)
  }
}
