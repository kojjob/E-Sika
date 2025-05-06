import { Controller } from "@hotwired/stimulus"

/**
 * Advanced dropdown controller
 * 
 * Example usage:
 * ```html
 * <div data-controller="dropdown">
 *   <button data-action="dropdown#toggle">Toggle Dropdown</button>
 *   <div data-dropdown-target="menu" class="hidden">
 *     <!-- Dropdown content -->
 *   </div>
 * </div>
 * ```
 */
export default class extends Controller {
  static targets = ["menu"]
  static values = {
    open: { type: Boolean, default: false },
    hover: Boolean,
    closeOnClick: { type: Boolean, default: true },
    closeOnClickOutside: { type: Boolean, default: true },
    placement: { type: String, default: "bottom-start" }
  }

  initialize() {
    this.close = this.close.bind(this)
    this.closeIfNotInDropdown = this.closeIfNotInDropdown.bind(this)
    this.positionMenu = this.positionMenu.bind(this)
  }

  connect() {
    if (this.closeOnClickOutsideValue) {
      document.addEventListener("click", this.closeIfNotInDropdown)
    }

    if (this.hasMenuTarget) {
      // Initialize Popper.js if available
      if (window.Popper) {
        this.initPopper()
      }
    }

    // Add hover event listeners if hover is enabled
    if (this.hoverValue) {
      this.element.addEventListener("mouseenter", this.open.bind(this))
      this.element.addEventListener("mouseleave", this.close.bind(this))
    }
  }

  disconnect() {
    document.removeEventListener("click", this.closeIfNotInDropdown)
    window.removeEventListener("resize", this.positionMenu)
    window.removeEventListener("scroll", this.positionMenu)

    if (this.hoverValue) {
      this.element.removeEventListener("mouseenter", this.open.bind(this))
      this.element.removeEventListener("mouseleave", this.close.bind(this))
    }

    // Clean up Popper instance
    if (this.popper) {
      this.popper.destroy()
      this.popper = null
    }
  }

  /**
   * Toggle the dropdown menu
   */
  toggle(event) {
    event.preventDefault()
    event.stopPropagation()

    if (this.openValue) {
      this.close()
    } else {
      this.open()
    }
  }

  /**
   * Open the dropdown menu
   */
  open() {
    if (!this.hasMenuTarget) return

    // Hide all other dropdowns on the page
    const otherDropdowns = document.querySelectorAll(
      `[data-controller="dropdown"]:not(#${this.element.id})`
    )
    otherDropdowns.forEach(dropdown => {
      const controller = this.application.getControllerForElementAndIdentifier(
        dropdown, "dropdown"
      )
      if (controller && controller.openValue) {
        controller.close()
      }
    })

    this.menuTarget.classList.remove("hidden")
    this.menuTarget.setAttribute("aria-hidden", "false")
    
    // Add animation classes
    this.menuTarget.classList.add("opacity-0", "scale-95")
    setTimeout(() => {
      this.menuTarget.classList.remove("opacity-0", "scale-95")
      this.menuTarget.classList.add("opacity-100", "scale-100")
    }, 10)
    
    this.openValue = true

    // Position the menu
    this.positionMenu()

    // Add event listeners for repositioning
    window.addEventListener("resize", this.positionMenu)
    window.addEventListener("scroll", this.positionMenu)
  }

  /**
   * Close the dropdown menu
   */
  close() {
    if (!this.hasMenuTarget || !this.openValue) return

    // Add animation classes
    this.menuTarget.classList.remove("opacity-100", "scale-100")
    this.menuTarget.classList.add("opacity-0", "scale-95")
    
    // Hide after animation
    setTimeout(() => {
      this.menuTarget.classList.add("hidden")
      this.menuTarget.classList.remove("opacity-0", "scale-95")
      this.menuTarget.setAttribute("aria-hidden", "true")
    }, 150)

    this.openValue = false

    // Remove event listeners for repositioning
    window.removeEventListener("resize", this.positionMenu)
    window.removeEventListener("scroll", this.positionMenu)
  }

  /**
   * Close dropdown if click is outside of the dropdown
   */
  closeIfNotInDropdown(event) {
    if (!this.openValue) return
    if (this.element.contains(event.target)) return
    this.close()
  }

  /**
   * Select an item in the dropdown and close it
   */
  select(event) {
    if (this.closeOnClickValue) {
      this.close()
    }
  }

  /**
   * Initialize Popper.js for positioning
   */
  initPopper() {
    const reference = this.element.querySelector("[data-action*='dropdown#toggle']")
    if (!reference) return

    if (window.Popper) {
      this.popper = window.Popper.createPopper(reference, this.menuTarget, {
        placement: this.placementValue,
        modifiers: [
          {
            name: 'offset',
            options: {
              offset: [0, 8],
            },
          },
          {
            name: 'preventOverflow',
            options: {
              padding: 8,
            },
          },
        ],
      })
    }
  }

  /**
   * Position the dropdown menu
   */
  positionMenu() {
    if (this.popper) {
      this.popper.update()
    } else {
      this.positionMenuManually()
    }
  }

  /**
   * Fallback method to position the menu without Popper.js
   */
  positionMenuManually() {
    if (!this.hasMenuTarget || !this.openValue) return

    const button = this.element.querySelector("[data-action*='dropdown#toggle']")
    if (!button) return

    const buttonRect = button.getBoundingClientRect()
    const menuRect = this.menuTarget.getBoundingClientRect()

    // Default is bottom-start placement
    let top = buttonRect.bottom
    let left = buttonRect.left

    // Adjust based on placement value
    switch (this.placementValue) {
      case "top":
        top = buttonRect.top - menuRect.height
        left = buttonRect.left + (buttonRect.width / 2) - (menuRect.width / 2)
        break
      case "top-start":
        top = buttonRect.top - menuRect.height
        left = buttonRect.left
        break
      case "top-end":
        top = buttonRect.top - menuRect.height
        left = buttonRect.right - menuRect.width
        break
      case "bottom":
        top = buttonRect.bottom
        left = buttonRect.left + (buttonRect.width / 2) - (menuRect.width / 2)
        break
      case "bottom-end":
        top = buttonRect.bottom
        left = buttonRect.right - menuRect.width
        break
      case "left":
        top = buttonRect.top + (buttonRect.height / 2) - (menuRect.height / 2)
        left = buttonRect.left - menuRect.width
        break
      case "right":
        top = buttonRect.top + (buttonRect.height / 2) - (menuRect.height / 2)
        left = buttonRect.right
        break
    }

    // Make sure the menu stays within the viewport
    const viewport = {
      width: window.innerWidth,
      height: window.innerHeight
    }

    if (left < 0) left = 10
    if (top < 0) top = 10
    if (left + menuRect.width > viewport.width) left = viewport.width - menuRect.width - 10
    if (top + menuRect.height > viewport.height) top = viewport.height - menuRect.height - 10

    // Apply position
    this.menuTarget.style.position = "fixed"
    this.menuTarget.style.top = `${top}px`
    this.menuTarget.style.left = `${left}px`
    this.menuTarget.style.zIndex = "50"
  }
}