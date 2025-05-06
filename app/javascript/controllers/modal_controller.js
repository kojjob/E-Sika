import { Controller } from "@hotwired/stimulus"

/**
 * Advanced modal controller with animations and keyboard support
 * 
 * Example usage:
 * ```html
 * <!-- Trigger button -->
 * <button data-action="modal#open" data-modal-id="my-modal">Open Modal</button>
 * 
 * <!-- Modal -->
 * <div id="my-modal" data-controller="modal" class="hidden" data-modal-allow-background-close-value="true">
 *   <div data-modal-target="overlay" class="modal-overlay" data-action="click->modal#backgroundClose"></div>
 *   <div data-modal-target="container" class="modal-container">
 *     <div class="modal-content">
 *       <div class="modal-header">
 *         <h3>Modal Title</h3>
 *         <button data-action="modal#close" aria-label="Close">&times;</button>
 *       </div>
 *       <div class="modal-body">
 *         Modal content here
 *       </div>
 *       <div class="modal-footer">
 *         <button data-action="modal#close">Close</button>
 *         <button data-action="click->modal#submitForm modal#close">Save</button>
 *       </div>
 *     </div>
 *   </div>
 * </div>
 * ```
 */
export default class extends Controller {
  static targets = ["container", "overlay", "form"]
  static values = {
    allowBackgroundClose: { type: Boolean, default: true },
    preventScroll: { type: Boolean, default: true },
    openClass: { type: String, default: "modal-open" },
    closeSelector: String
  }

  initialize() {
    this.handleKeyDown = this.handleKeyDown.bind(this)
    this.originalPadding = ""
    this.originalOverflow = ""
  }

  connect() {
    // Add ARIA attributes
    this.element.setAttribute("role", "dialog")
    this.element.setAttribute("aria-modal", "true")
    
    if (this.hasContainerTarget) {
      this.containerTarget.setAttribute("role", "document")
    }
    
    // Store id for reference by open buttons
    this.modalId = this.element.id
  }

  disconnect() {
    // Remove event listeners when controller is disconnected
    document.removeEventListener("keydown", this.handleKeyDown)
  }

  /**
   * Open the modal
   * @param {Event} event - The DOM event
   */
  open(event) {
    // Handle both direct call on controller element and calls from buttons
    const modalId = event?.currentTarget?.dataset?.modalId || this.modalId
    const modal = modalId ? document.getElementById(modalId) : this.element
    
    if (!modal) return
    
    // Get the controller instance
    let controller = this
    if (modal !== this.element) {
      controller = this.application.getControllerForElementAndIdentifier(modal, "modal")
      if (!controller) return
    }
    
    controller.doOpen()
    
    // Prevent default behavior
    if (event) event.preventDefault()
  }

  /**
   * Implementation of modal opening logic
   */
  doOpen() {
    // Add the openClass to the body
    document.body.classList.add(this.openClassValue)
    
    // Save original body styles
    if (this.preventScrollValue) {
      this.originalPadding = document.body.style.paddingRight
      this.originalOverflow = document.body.style.overflow
      
      // Add padding to body to prevent content shift when scrollbar disappears
      const scrollbarWidth = window.innerWidth - document.documentElement.clientWidth
      if (scrollbarWidth > 0) {
        document.body.style.paddingRight = `${scrollbarWidth}px`
      }
      
      // Prevent scrolling
      document.body.style.overflow = "hidden"
    }
    
    // Show the modal
    this.element.classList.remove("hidden")
    
    // Add animation classes
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.add("opacity-0")
      setTimeout(() => {
        this.overlayTarget.classList.remove("opacity-0")
      }, 10)
    }
    
    if (this.hasContainerTarget) {
      this.containerTarget.classList.add("opacity-0", "translate-y-4", "sm:translate-y-0", "sm:scale-95")
      setTimeout(() => {
        this.containerTarget.classList.remove("opacity-0", "translate-y-4", "sm:translate-y-0", "sm:scale-95")
        this.containerTarget.classList.add("opacity-100", "translate-y-0", "sm:scale-100")
      }, 10)
    }
    
    // Set focus to first focusable element
    setTimeout(() => this.setInitialFocus(), 100)
    
    // Add event listeners
    document.addEventListener("keydown", this.handleKeyDown)
    
    // Dispatch event
    this.element.dispatchEvent(new CustomEvent("modal:opened", { bubbles: true }))
  }

  /**
   * Close the modal
   * @param {Event} event - The DOM event
   */
  close(event) {
    if (event) event.preventDefault()
    
    // Add animation classes for closing
    if (this.hasOverlayTarget) {
      this.overlayTarget.classList.add("opacity-0")
    }
    
    if (this.hasContainerTarget) {
      this.containerTarget.classList.remove("opacity-100", "translate-y-0", "sm:scale-100")
      this.containerTarget.classList.add("opacity-0", "translate-y-4", "sm:translate-y-0", "sm:scale-95")
    }
    
    // Hide the modal after animation
    setTimeout(() => {
      this.element.classList.add("hidden")
      document.body.classList.remove(this.openClassValue)
      
      // Restore original body styles
      if (this.preventScrollValue) {
        document.body.style.paddingRight = this.originalPadding
        document.body.style.overflow = this.originalOverflow
      }
      
      // Dispatch event
      this.element.dispatchEvent(new CustomEvent("modal:closed", { bubbles: true }))
    }, 200)
    
    // Remove event listeners
    document.removeEventListener("keydown", this.handleKeyDown)
  }

  /**
   * Close the modal if background is clicked
   * @param {Event} event - The DOM event
   */
  backgroundClose(event) {
    if (this.allowBackgroundCloseValue && event.target === this.overlayTarget) {
      this.close(event)
    }
  }

  /**
   * Handle keyboard events
   * @param {KeyboardEvent} event - Keyboard event
   */
  handleKeyDown(event) {
    if (event.key === "Escape") {
      this.close(event)
    } else if (event.key === "Tab") {
      this.maintainFocus(event)
    }
  }

  /**
   * Submit the form in the modal
   */
  submitForm(event) {
    if (this.hasFormTarget) {
      this.formTarget.requestSubmit()
    }
  }

  /**
   * Set focus to the first focusable element in the modal
   */
  setInitialFocus() {
    // Find first focusable element
    const focusable = this.getFocusableElements()
    if (focusable.length > 0) {
      // Focus on first element with autofocus attribute or first focusable element
      const autoFocusElement = Array.from(focusable).find(el => el.hasAttribute("autofocus"))
      if (autoFocusElement) {
        autoFocusElement.focus()
      } else {
        focusable[0].focus()
      }
    }
  }

  /**
   * Maintain focus within the modal
   * @param {KeyboardEvent} event - Keyboard event
   */
  maintainFocus(event) {
    const focusable = this.getFocusableElements()
    if (focusable.length === 0) return
    
    const firstFocusableEl = focusable[0]
    const lastFocusableEl = focusable[focusable.length - 1]
    
    if (event.shiftKey && document.activeElement === firstFocusableEl) {
      lastFocusableEl.focus()
      event.preventDefault()
    } else if (!event.shiftKey && document.activeElement === lastFocusableEl) {
      firstFocusableEl.focus()
      event.preventDefault()
    }
  }

  /**
   * Get all focusable elements within the modal
   * @returns {NodeListOf<Element>} List of focusable elements
   */
  getFocusableElements() {
    const selector = 'button:not([disabled]), [href], input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])';
    return this.element.querySelectorAll(selector)
  }
  
  /**
   * Open a modal from a button on the page
   * @param {Event} event - The DOM event
   */
  static openModal(event) {
    const modalId = event.currentTarget.dataset.modalTarget
    if (!modalId) return
    
    const modal = document.getElementById(modalId)
    if (!modal) return
    
    const controller = this.application.getControllerForElementAndIdentifier(modal, "modal")
    if (controller) {
      controller.open(event)
    }
  }
}