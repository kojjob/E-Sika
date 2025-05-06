import { Controller } from "@hotwired/stimulus"

/**
 * Cart item controller for handling quantity updates and other cart interactions
 */
export default class extends Controller {
  static targets = ["quantity"]

  connect() {
    // Initialize any cart item functionality
  }

  /**
   * Update item quantity via AJAX
   */
  updateQuantity() {
    // Debounce to prevent too many requests
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      // Get the form and submit it
      const form = this.element
      const formData = new FormData(form)
      
      fetch(form.action, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
          'Accept': 'application/json'
        },
        body: formData
      })
      .then(response => response.json())
      .then(data => {
        if (data.success) {
          // Update the UI
          this.updateLineItemTotal(data.item_total)
          this.updateCartTotal(data.cart_total)
          this.showNotification('Cart updated')
        }
      })
      .catch(error => {
        console.error('Error updating cart:', error)
        this.showNotification('Error updating cart', 'error')
      })
    }, 500)
  }

  /**
   * Update the line item total display
   */
  updateLineItemTotal(total) {
    const lineItem = this.element.closest('li')
    if (lineItem) {
      const totalElement = lineItem.querySelector('.line-item-total')
      if (totalElement) {
        totalElement.textContent = this.formatMoney(total)
      }
    }
  }

  /**
   * Update cart totals in the order summary
   */
  updateCartTotal(total) {
    const cartTotalElement = document.getElementById('cart-total')
    if (cartTotalElement) {
      cartTotalElement.textContent = this.formatMoney(total)
    }
  }

  /**
   * Format money value with currency
   */
  formatMoney(value) {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD'
    }).format(value)
  }

  /**
   * Show notification using the notification controller
   */
  showNotification(message, type = 'success') {
    const event = new CustomEvent('notification', {
      bubbles: true,
      detail: { message, type }
    })
    this.element.dispatchEvent(event)
  }
}