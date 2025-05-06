import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="product"
export default class extends Controller {
  connect() {
    console.log("Product controller connected")
    this.initQuantitySelector()
  }

  // Image gallery functionality
  switchImage(event) {
    const thumbnail = event.currentTarget
    const fullImageUrl = thumbnail.dataset.fullImage
    const mainImage = document.getElementById('main-product-image')
    
    // Update main image
    if (mainImage) {
      mainImage.src = fullImageUrl
    }
    
    // Update active thumbnail
    const thumbnails = document.querySelectorAll('.gallery-thumbnail')
    thumbnails.forEach(thumb => {
      thumb.classList.remove('active', 'ring-2', 'ring-indigo-500')
    })
    thumbnail.classList.add('active', 'ring-2', 'ring-indigo-500')
  }
  
  // Image zoom functionality
  toggleZoom() {
    const overlay = document.getElementById('image-zoom-overlay')
    if (overlay) {
      overlay.classList.toggle('hidden')
      document.body.classList.toggle('overflow-hidden')
    }
  }
  
  // Variant selection
  selectVariant(event) {
    const variantButton = event.currentTarget
    const variantId = variantButton.dataset.variantId
    
    // Update active variant in the same option group
    const optionGroup = variantButton.closest('.variant-selector')
    const variantButtons = optionGroup.querySelectorAll('.variant-option')
    
    variantButtons.forEach(button => {
      button.classList.remove('selected')
    })
    
    variantButton.classList.add('selected')
    
    // Here you would typically update price, availability, etc. based on the selected variant
    console.log(`Selected variant ID: ${variantId}`)
  }
  
  // Quantity selector
  initQuantitySelector() {
    const decrementButton = document.querySelector('[data-action="decrement"]')
    const incrementButton = document.querySelector('[data-action="increment"]')
    const quantityInput = document.getElementById('quantity')
    
    if (!decrementButton || !incrementButton || !quantityInput) return
    
    decrementButton.addEventListener('click', () => {
      const currentValue = parseInt(quantityInput.value)
      if (currentValue > parseInt(quantityInput.min || 1)) {
        quantityInput.value = currentValue - 1
        quantityInput.dispatchEvent(new Event('change'))
      }
    })
    
    incrementButton.addEventListener('click', () => {
      const currentValue = parseInt(quantityInput.value)
      const max = parseInt(quantityInput.max)
      if (!max || currentValue < max) {
        quantityInput.value = currentValue + 1
        quantityInput.dispatchEvent(new Event('change'))
      }
    })
  }
}
