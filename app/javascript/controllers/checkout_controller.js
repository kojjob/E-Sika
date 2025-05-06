import { Controller } from "@hotwired/stimulus"

/**
 * Checkout controller for handling multi-step checkout flow
 * 
 * Manages transitions between checkout steps, form validation,
 * and dynamic UI updates during the checkout process.
 */
export default class extends Controller {
  static targets = [
    "step", "stepIndicator", "nextButton", "prevButton", 
    "shippingForm", "billingForm", "paymentForm",
    "summary", "shippingMethod", "paymentMethod",
    "subtotalAmount", "taxAmount", "shippingAmount", "discountAmount", "totalAmount",
    "sameAsShipping", "expressCheckout"
  ]
  
  static values = {
    currentStep: { type: Number, default: 0 },
    totalSteps: Number,
    cartUpdateUrl: String,
    shippingRatesUrl: String,
    applyCouponUrl: String
  }

  connect() {
    this.setupEventListeners()
    this.updateStepVisibility()
    this.updateStepIndicators()
    this.updateSummary()
    
    // Initialize address fields with autocomplete if available
    if (window.google && window.google.maps) {
      this.initAddressAutocomplete()
    }
  }

  setupEventListeners() {
    // Listen for shipping method changes to update totals
    this.element.addEventListener('change', event => {
      if (event.target.name === 'shipping_method') {
        this.updateShippingCost(event.target.value)
      }
    })
    
    // Listen for payment method changes
    this.element.addEventListener('change', event => {
      if (event.target.name === 'payment_method') {
        this.togglePaymentForms(event.target.value)
      }
    })
    
    // Listen for coupon input
    const couponForm = this.element.querySelector('.coupon-form')
    if (couponForm) {
      couponForm.addEventListener('submit', event => {
        event.preventDefault()
        this.applyCoupon(event.target.querySelector('input[name="coupon_code"]').value)
      })
    }
  }
  
  /**
   * Initialize address autocomplete using Google Places API
   */
  initAddressAutocomplete() {
    const addressFields = this.element.querySelectorAll('.address-autocomplete')
    
    addressFields.forEach(field => {
      const autocomplete = new google.maps.places.Autocomplete(field, { types: ['address'] })
      
      autocomplete.addListener('place_changed', () => {
        const place = autocomplete.getPlace()
        this.fillAddressFields(place, field.dataset.addressType)
      })
    })
  }
  
  /**
   * Fill address fields from Google Places API result
   */
  fillAddressFields(place, addressType) {
    if (!place.address_components) return
    
    const componentMap = {
      street_number: 'street_number',
      route: 'street_name',
      locality: 'city',
      administrative_area_level_1: 'province',
      country: 'country',
      postal_code: 'zip'
    }
    
    // Reset address fields first
    Object.values(componentMap).forEach(field => {
      const element = this.element.querySelector(`[name="${addressType}[${field}]"]`)
      if (element) element.value = ''
    })
    
    // Fill with place data
    place.address_components.forEach(component => {
      const type = component.types[0]
      if (componentMap[type]) {
        const field = this.element.querySelector(`[name="${addressType}[${componentMap[type]}]"]`)
        if (field) field.value = component.long_name
      }
    })
    
    // If it's shipping address, fetch shipping rates
    if (addressType === 'shipping') {
      this.fetchShippingRates()
    }
  }

  /**
   * Go to the next step in checkout
   */
  nextStep() {
    // Validate current step before proceeding
    if (!this.validateCurrentStep()) return
    
    // Special handling for shipping step
    if (this.currentStepValue === 0) {
      this.saveShippingInfo()
    }
    
    // Special handling for billing step
    if (this.currentStepValue === 1) {
      this.saveBillingInfo()
    }
    
    // Increment step counter
    this.currentStepValue++
    
    // Update UI for new step
    this.updateStepVisibility()
    this.updateStepIndicators()
    this.scrollToTop()
    
    // Special handling for payment step
    if (this.currentStepValue === 2) {
      this.initializePaymentForms()
    }
  }

  /**
   * Go to the previous step in checkout
   */
  prevStep() {
    if (this.currentStepValue > 0) {
      this.currentStepValue--
      this.updateStepVisibility()
      this.updateStepIndicators()
      this.scrollToTop()
    }
  }
  
  /**
   * Jump to a specific step
   */
  goToStep(event) {
    const requestedStep = parseInt(event.currentTarget.dataset.step)
    
    // Only allow going back to previous steps or current step
    if (requestedStep <= this.currentStepValue) {
      this.currentStepValue = requestedStep
      this.updateStepVisibility()
      this.updateStepIndicators()
      this.scrollToTop()
    }
  }

  /**
   * Update which step is visible
   */
  updateStepVisibility() {
    this.stepTargets.forEach((step, index) => {
      if (index === this.currentStepValue) {
        step.classList.remove('hidden')
      } else {
        step.classList.add('hidden')
      }
    })
    
    // Update buttons visibility
    if (this.hasPrevButtonTarget) {
      this.prevButtonTarget.classList.toggle('hidden', this.currentStepValue === 0)
    }
    
    if (this.hasNextButtonTarget) {
      // Change button text on final step
      if (this.currentStepValue === this.totalStepsValue - 1) {
        this.nextButtonTarget.textContent = 'Complete Order'
        this.nextButtonTarget.classList.remove('bg-blue-600', 'hover:bg-blue-700')
        this.nextButtonTarget.classList.add('bg-green-600', 'hover:bg-green-700')
      } else {
        this.nextButtonTarget.textContent = 'Continue'
        this.nextButtonTarget.classList.add('bg-blue-600', 'hover:bg-blue-700')
        this.nextButtonTarget.classList.remove('bg-green-600', 'hover:bg-green-700')
      }
    }
  }

  /**
   * Update step indicators (progress bar/circles)
   */
  updateStepIndicators() {
    this.stepIndicatorTargets.forEach((indicator, index) => {
      // Reset all classes first
      indicator.classList.remove('bg-blue-600', 'text-white', 'border-blue-600', 'text-blue-600')
      
      if (index < this.currentStepValue) {
        // Completed steps
        indicator.classList.add('bg-blue-600', 'text-white')
        indicator.innerHTML = `
          <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
          </svg>
        `
      } else if (index === this.currentStepValue) {
        // Current step
        indicator.classList.add('border-blue-600', 'text-blue-600')
        indicator.textContent = index + 1
      } else {
        // Future steps
        indicator.classList.add('text-gray-500')
        indicator.textContent = index + 1
      }
    })
  }
  
  /**
   * Toggle the billing form when "Same as shipping" is checked
   */
  toggleBillingForm() {
    if (this.hasSameAsShippingTarget && this.hasBillingFormTarget) {
      const isChecked = this.sameAsShippingTarget.checked
      
      // Toggle form fields
      this.billingFormTarget.querySelectorAll('input, select').forEach(input => {
        input.disabled = isChecked
      })
      
      if (isChecked) {
        this.billingFormTarget.classList.add('opacity-50')
        this.copyShippingToBilling()
      } else {
        this.billingFormTarget.classList.remove('opacity-50')
      }
    }
  }
  
  /**
   * Copy shipping address to billing address
   */
  copyShippingToBilling() {
    if (!this.hasShippingFormTarget || !this.hasBillingFormTarget) return
    
    const shippingInputs = this.shippingFormTarget.querySelectorAll('input, select')
    
    shippingInputs.forEach(input => {
      if (input.name.startsWith('shipping[')) {
        const billingName = input.name.replace('shipping[', 'billing[')
        const billingInput = this.billingFormTarget.querySelector(`[name="${billingName}"]`)
        
        if (billingInput) {
          billingInput.value = input.value
        }
      }
    })
  }
  
  /**
   * Validate the current step
   */
  validateCurrentStep() {
    let isValid = true
    let currentForm
    
    // Determine which form to validate based on current step
    if (this.currentStepValue === 0 && this.hasShippingFormTarget) {
      currentForm = this.shippingFormTarget
    } else if (this.currentStepValue === 1 && this.hasBillingFormTarget) {
      if (this.hasSameAsShippingTarget && this.sameAsShippingTarget.checked) {
        return true // Skip validation if using shipping address
      }
      currentForm = this.billingFormTarget
    } else if (this.currentStepValue === 2 && this.hasPaymentFormTarget) {
      currentForm = this.paymentFormTarget
      
      // Special validation for payment methods
      const selectedMethod = currentForm.querySelector('input[name="payment_method"]:checked')
      if (!selectedMethod) {
        this.showError('Please select a payment method')
        return false
      }
      
      // Additional payment method specific validation
      return this.validatePaymentMethod(selectedMethod.value)
    }
    
    if (!currentForm) return true
    
    // Check all required fields
    const requiredFields = currentForm.querySelectorAll('[required]')
    requiredFields.forEach(field => {
      if (!field.value.trim()) {
        isValid = false
        field.classList.add('border-red-500', 'focus:ring-red-500')
        
        // Add error message after the field if not already present
        if (!field.nextElementSibling?.classList.contains('text-red-500')) {
          const errorMsg = document.createElement('p')
          errorMsg.classList.add('mt-1', 'text-sm', 'text-red-500')
          errorMsg.textContent = `${field.dataset.label || 'This field'} is required`
          field.parentNode.insertBefore(errorMsg, field.nextSibling)
        }
      } else {
        field.classList.remove('border-red-500', 'focus:ring-red-500')
        
        // Remove any existing error message
        if (field.nextElementSibling?.classList.contains('text-red-500')) {
          field.nextElementSibling.remove()
        }
      }
    })
    
    if (!isValid) {
      this.showError('Please fill out all required fields')
    }
    
    return isValid
  }
  
  /**
   * Validate payment method specific fields
   */
  validatePaymentMethod(method) {
    switch (method) {
      case 'credit_card':
        // Check if using Stripe or custom form
        if (window.Stripe && this.stripeElements) {
          return this.validateStripeForm()
        } else {
          return this.validateCreditCardForm()
        }
      case 'paypal':
        return true // Validation handled by PayPal
      case 'bank_transfer':
        return this.validateBankTransferForm()
      default:
        return true
    }
  }
  
  /**
   * Show error message in a toast notification
   */
  showError(message) {
    // Dispatch notification event
    const event = new CustomEvent('notification', {
      bubbles: true,
      detail: { message, type: 'error' }
    })
    this.element.dispatchEvent(event)
    
    // Also show at top of form
    const errorContainer = this.element.querySelector('.checkout-errors')
    if (errorContainer) {
      errorContainer.textContent = message
      errorContainer.classList.remove('hidden')
      
      // Auto-hide after 5 seconds
      setTimeout(() => {
        errorContainer.classList.add('hidden')
      }, 5000)
    }
  }
  
  /**
   * Show success message
   */
  showSuccess(message) {
    // Dispatch notification event
    const event = new CustomEvent('notification', {
      bubbles: true,
      detail: { message, type: 'success' }
    })
    this.element.dispatchEvent(event)
  }
  
  /**
   * Save shipping information
   */
  saveShippingInfo() {
    if (!this.hasShippingFormTarget) return
    
    // Update order summary with selected shipping method
    const selectedShipping = this.element.querySelector('input[name="shipping_method"]:checked')
    if (selectedShipping && this.hasShippingMethodTarget) {
      const shippingLabel = selectedShipping.nextElementSibling.textContent
      this.shippingMethodTarget.textContent = shippingLabel
    }
    
    // Update summary
    this.updateSummary()
  }
  
  /**
   * Save billing information
   */
  saveBillingInfo() {
    // Nothing specific needed here at the moment
    // We'll collect all form data at final submission
  }
  
  /**
   * Fetch shipping rates based on address
   */
  fetchShippingRates() {
    if (!this.hasShippingRatesUrlValue) return
    
    const shippingData = new FormData(this.shippingFormTarget)
    
    fetch(this.shippingRatesUrlValue, {
      method: 'POST',
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Accept': 'application/json'
      },
      body: shippingData
    })
    .then(response => response.json())
    .then(data => {
      this.updateShippingOptions(data.shipping_rates)
    })
    .catch(error => {
      console.error('Error fetching shipping rates:', error)
      this.showError('Could not fetch shipping rates. Please check your address.')
    })
  }
  
  /**
   * Update shipping options based on rates returned from the server
   */
  updateShippingOptions(rates) {
    const shippingOptions = this.element.querySelector('.shipping-options')
    if (!shippingOptions) return
    
    // Clear existing options
    shippingOptions.innerHTML = ''
    
    if (rates.length === 0) {
      shippingOptions.innerHTML = `
        <div class="p-4 rounded-md bg-yellow-50 border border-yellow-200">
          <p class="text-sm text-yellow-700">No shipping options available for this address. Please check your address or contact customer support.</p>
        </div>
      `
      return
    }
    
    // Add new options
    rates.forEach((rate, index) => {
      const option = document.createElement('div')
      option.className = 'relative flex items-start py-4'
      option.innerHTML = `
        <div class="min-w-0 flex-1 text-sm">
          <label for="shipping-${rate.id}" class="font-medium text-gray-700 cursor-pointer">
            ${rate.name}
            <p class="text-gray-500">${rate.description || 'Estimated delivery time: 3-5 business days'}</p>
          </label>
        </div>
        <div class="ml-3 flex items-center">
          <input id="shipping-${rate.id}" name="shipping_method" type="radio" class="h-4 w-4 text-blue-600 border-gray-300 focus:ring-blue-500" value="${rate.id}" ${index === 0 ? 'checked' : ''}>
          <span class="ml-3 text-gray-700 font-medium">${this.formatMoney(rate.price)}</span>
        </div>
      `
      shippingOptions.appendChild(option)
    })
    
    // Update totals based on default selected option
    this.updateShippingCost(rates[0].id)
  }
  
  /**
   * Update shipping cost in the summary
   */
  updateShippingCost(rateId) {
    const selectedShipping = this.element.querySelector(`input[id="shipping-${rateId}"]`)
    if (!selectedShipping) return
    
    const shippingPrice = selectedShipping.parentNode.querySelector('span').textContent
    
    if (this.hasShippingAmountTarget) {
      this.shippingAmountTarget.textContent = shippingPrice
    }
    
    this.updateTotals()
  }
  
  /**
   * Apply coupon code
   */
  applyCoupon(code) {
    if (!code || !this.hasApplyCouponUrlValue) return
    
    fetch(this.applyCouponUrlValue, {
      method: 'POST',
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
      body: JSON.stringify({ code })
    })
    .then(response => response.json())
    .then(data => {
      if (data.success) {
        this.showSuccess(`Coupon "${code}" applied successfully!`)
        this.updateSummary()
      } else {
        this.showError(data.message || 'Invalid coupon code')
      }
    })
    .catch(error => {
      console.error('Error applying coupon:', error)
      this.showError('Could not apply coupon. Please try again.')
    })
  }
  
  /**
   * Update order summary with current cart data
   */
  updateSummary() {
    if (!this.hasCartUpdateUrlValue) return
    
    fetch(this.cartUpdateUrlValue, {
      headers: {
        'Accept': 'application/json'
      }
    })
    .then(response => response.json())
    .then(data => {
      if (this.hasSubtotalAmountTarget) {
        this.subtotalAmountTarget.textContent = this.formatMoney(data.subtotal)
      }
      
      if (this.hasTaxAmountTarget) {
        this.taxAmountTarget.textContent = this.formatMoney(data.tax)
      }
      
      if (this.hasDiscountAmountTarget && data.discount > 0) {
        this.discountAmountTarget.textContent = `-${this.formatMoney(data.discount)}`
        this.discountAmountTarget.parentElement.classList.remove('hidden')
      } else if (this.hasDiscountAmountTarget) {
        this.discountAmountTarget.parentElement.classList.add('hidden')
      }
      
      if (this.hasTotalAmountTarget) {
        this.totalAmountTarget.textContent = this.formatMoney(data.total)
      }
      
      // Update line items
      if (this.hasSummaryTarget) {
        const itemsList = this.summaryTarget.querySelector('.items-list')
        if (itemsList) {
          this.updateLineItems(itemsList, data.items)
        }
      }
    })
    .catch(error => {
      console.error('Error updating summary:', error)
    })
  }
  
  /**
   * Update line items in the summary
   */
  updateLineItems(container, items) {
    container.innerHTML = ''
    
    items.forEach(item => {
      const itemElement = document.createElement('div')
      itemElement.className = 'flex py-2 border-b border-gray-200'
      itemElement.innerHTML = `
        <div class="flex-shrink-0 w-16 h-16 border border-gray-200 rounded overflow-hidden">
          <img src="${item.image_url}" alt="${item.title}" class="w-full h-full object-center object-cover">
        </div>
        <div class="ml-4 flex-1 flex flex-col">
          <div>
            <div class="flex justify-between text-base font-medium text-gray-900">
              <h3>${item.title}</h3>
              <p class="ml-4">${this.formatMoney(item.price)}</p>
            </div>
            <p class="mt-1 text-sm text-gray-500">${item.variant_title || ''}</p>
          </div>
          <div class="flex-1 flex items-end justify-between text-sm">
            <p class="text-gray-500">Qty ${item.quantity}</p>
          </div>
        </div>
      `
      container.appendChild(itemElement)
    })
  }
  
  /**
   * Update totals based on current values
   */
  updateTotals() {
    // This function assumes we're working with the displayed values
    // and calculates the final total based on them
    if (!this.hasSubtotalAmountTarget || !this.hasTaxAmountTarget || 
        !this.hasShippingAmountTarget || !this.hasTotalAmountTarget) return
    
    const subtotal = this.parseMoney(this.subtotalAmountTarget.textContent)
    const tax = this.parseMoney(this.taxAmountTarget.textContent)
    const shipping = this.parseMoney(this.shippingAmountTarget.textContent)
    
    let discount = 0
    if (this.hasDiscountAmountTarget && !this.discountAmountTarget.parentElement.classList.contains('hidden')) {
      discount = this.parseMoney(this.discountAmountTarget.textContent.replace('-', ''))
    }
    
    const total = subtotal + tax + shipping - discount
    this.totalAmountTarget.textContent = this.formatMoney(total)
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
   * Parse money string to number
   */
  parseMoney(str) {
    return parseFloat(str.replace(/[^0-9.-]+/g, '')) || 0
  }
  
  /**
   * Toggle payment method specific forms
   */
  togglePaymentForms(method) {
    const paymentForms = this.element.querySelectorAll('.payment-method-form')
    paymentForms.forEach(form => {
      form.classList.add('hidden')
    })
    
    const selectedForm = this.element.querySelector(`.payment-method-form[data-method="${method}"]`)
    if (selectedForm) {
      selectedForm.classList.remove('hidden')
    }
    
    // Update payment method in the summary
    if (this.hasPaymentMethodTarget) {
      const methodLabel = this.element.querySelector(`label[for="payment-${method}"]`).textContent.trim()
      this.paymentMethodTarget.textContent = methodLabel
    }
  }
  
  /**
   * Initialize payment method forms
   */
  initializePaymentForms() {
    // Initialize Stripe if available
    if (window.Stripe && !this.stripeInitialized) {
      this.initializeStripe()
    }
    
    // Initialize PayPal if available
    if (window.paypal && !this.paypalInitialized) {
      this.initializePayPal()
    }
  }
  
  /**
   * Initialize Stripe Elements
   */
  initializeStripe() {
    const stripeKey = this.element.dataset.stripeKey
    if (!stripeKey) return
    
    const stripe = Stripe(stripeKey)
    const elements = stripe.elements()
    
    // Create card element
    const cardElement = elements.create('card', {
      style: {
        base: {
          fontSize: '16px',
          color: '#32325d',
          fontFamily: '"Helvetica Neue", Helvetica, sans-serif',
          '::placeholder': {
            color: '#aab7c4'
          }
        },
        invalid: {
          color: '#fa755a',
          iconColor: '#fa755a'
        }
      }
    })
    
    const cardContainer = this.element.querySelector('#card-element')
    if (cardContainer) {
      cardElement.mount(cardContainer)
      
      // Handle validation errors
      cardElement.on('change', event => {
        const displayError = this.element.querySelector('#card-errors')
        if (displayError) {
          if (event.error) {
            displayError.textContent = event.error.message
            displayError.classList.remove('hidden')
          } else {
            displayError.textContent = ''
            displayError.classList.add('hidden')
          }
        }
      })
      
      // Store for later use
      this.stripe = stripe
      this.stripeElements = elements
      this.cardElement = cardElement
      this.stripeInitialized = true
    }
  }
  
  /**
   * Initialize PayPal buttons
   */
  initializePayPal() {
    const paypalContainer = this.element.querySelector('#paypal-button-container')
    if (!paypalContainer || !window.paypal) return
    
    window.paypal.Buttons({
      createOrder: (data, actions) => {
        // Get order details from our summary
        return actions.order.create({
          purchase_units: [{
            amount: {
              value: this.parseMoney(this.totalAmountTarget.textContent)
            }
          }]
        })
      },
      onApprove: (data, actions) => {
        // Capture funds
        return actions.order.capture().then(details => {
          // Store payment details in hidden field
          const paymentDetails = this.element.querySelector('#paypal-payment-details')
          if (paymentDetails) {
            paymentDetails.value = JSON.stringify(details)
          }
          
          // Submit the form to complete checkout
          this.completeOrder()
        })
      },
      onError: err => {
        this.showError('PayPal payment failed: ' + err.message)
      }
    }).render(paypalContainer)
    
    this.paypalInitialized = true
  }
  
  /**
   * Validate Stripe form
   */
  validateStripeForm() {
    // If we're not using Stripe, consider it valid
    if (!this.stripe || !this.cardElement) return true
    
    // The validation is handled by Stripe.js
    // We just check if there are visible errors
    const errorElement = this.element.querySelector('#card-errors')
    if (errorElement && !errorElement.classList.contains('hidden') && errorElement.textContent.trim() !== '') {
      return false
    }
    
    return true
  }
  
  /**
   * Validate credit card form (custom implementation)
   */
  validateCreditCardForm() {
    const form = this.element.querySelector('.payment-method-form[data-method="credit_card"]')
    if (!form) return true
    
    // Check all required fields
    let isValid = true
    const requiredFields = form.querySelectorAll('[required]')
    requiredFields.forEach(field => {
      if (!field.value.trim()) {
        isValid = false
        field.classList.add('border-red-500')
      } else {
        field.classList.remove('border-red-500')
      }
    })
    
    // Validate card number format
    const cardNumber = form.querySelector('#card_number')
    if (cardNumber && cardNumber.value) {
      const clean = cardNumber.value.replace(/\s+/g, '')
      if (!/^\d{13,19}$/.test(clean)) {
        isValid = false
        cardNumber.classList.add('border-red-500')
        this.showError('Please enter a valid card number')
      }
    }
    
    // Validate expiration date
    const expMonth = form.querySelector('#exp_month')
    const expYear = form.querySelector('#exp_year')
    if (expMonth && expYear && expMonth.value && expYear.value) {
      const month = parseInt(expMonth.value)
      const year = parseInt(expYear.value)
      const currentDate = new Date()
      const currentYear = currentDate.getFullYear()
      const currentMonth = currentDate.getMonth() + 1 // JS months are 0-11
      
      if (year < currentYear || (year === currentYear && month < currentMonth)) {
        isValid = false
        expMonth.classList.add('border-red-500')
        expYear.classList.add('border-red-500')
        this.showError('Card expiration date is in the past')
      }
    }
    
    // Validate CVV
    const cvv = form.querySelector('#cvv')
    if (cvv && cvv.value) {
      if (!/^\d{3,4}$/.test(cvv.value)) {
        isValid = false
        cvv.classList.add('border-red-500')
        this.showError('Please enter a valid security code')
      }
    }
    
    return isValid
  }
  
  /**
   * Validate bank transfer form
   */
  validateBankTransferForm() {
    // Basic validation, can be expanded
    const form = this.element.querySelector('.payment-method-form[data-method="bank_transfer"]')
    if (!form) return true
    
    let isValid = true
    const requiredFields = form.querySelectorAll('[required]')
    requiredFields.forEach(field => {
      if (!field.value.trim()) {
        isValid = false
        field.classList.add('border-red-500')
      } else {
        field.classList.remove('border-red-500')
      }
    })
    
    return isValid
  }
  
  /**
   * Process the payment and complete order
   */
  completeOrder() {
    if (this.currentStepValue !== this.totalStepsValue - 1) {
      this.nextStep()
      return
    }
    
    // Validate final step
    if (!this.validateCurrentStep()) return
    
    const paymentMethod = this.element.querySelector('input[name="payment_method"]:checked').value
    
    // Handle payment processing differently based on method
    switch (paymentMethod) {
      case 'credit_card':
        if (this.stripe && this.cardElement) {
          this.processStripePayment()
        } else {
          this.submitCheckoutForm()
        }
        break
      case 'paypal':
        // PayPal is handled through its SDK, form is submitted after approval
        // Check if we already have payment details
        if (this.element.querySelector('#paypal-payment-details').value) {
          this.submitCheckoutForm()
        } else {
          // The PayPal button wasn't clicked yet
          this.showError('Please complete the PayPal payment process')
        }
        break
      default:
        // For other methods, just submit the form
        this.submitCheckoutForm()
        break
    }
  }
  
  /**
   * Process Stripe payment
   */
  processStripePayment() {
    // Show loading state
    this.setLoadingState(true, 'Processing payment...')
    
    const form = this.element.querySelector('form')
    const name = form.querySelector('#billing-name').value
    
    this.stripe.createPaymentMethod('card', this.cardElement, {
      billing_details: { name }
    }).then(result => {
      if (result.error) {
        // Show error to customer
        this.showError(result.error.message)
        this.setLoadingState(false)
      } else {
        // Send payment method ID to server
        const paymentMethodInput = document.createElement('input')
        paymentMethodInput.setAttribute('type', 'hidden')
        paymentMethodInput.setAttribute('name', 'payment_method_id')
        paymentMethodInput.setAttribute('value', result.paymentMethod.id)
        form.appendChild(paymentMethodInput)
        
        // Submit the form
        this.submitCheckoutForm()
      }
    })
  }
  
  /**
   * Submit the checkout form to create the order
   */
  submitCheckoutForm() {
    // Show loading state
    this.setLoadingState(true, 'Creating your order...')
    
    const form = this.element.querySelector('form')
    if (!form) return
    
    // Submit form
    form.submit()
  }
  
  /**
   * Set loading state during form submission
   */
  setLoadingState(isLoading, message = 'Loading...') {
    const button = this.nextButtonTarget
    if (!button) return
    
    if (isLoading) {
      button.disabled = true
      button.classList.add('opacity-75', 'cursor-not-allowed')
      
      // Store original text and add spinner
      button.dataset.originalText = button.textContent
      button.innerHTML = `
        <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        ${message}
      `
      
      // Add loading overlay
      const overlay = document.createElement('div')
      overlay.className = 'fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50'
      overlay.id = 'loading-overlay'
      overlay.innerHTML = `
        <div class="bg-white p-6 rounded-lg shadow-xl max-w-md w-full">
          <div class="flex items-center">
            <svg class="animate-spin -ml-1 mr-3 h-8 w-8 text-blue-600" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            <h3 class="text-lg font-semibold text-gray-900">${message}</h3>
          </div>
          <p class="mt-2 text-gray-600">Please don't close this page or refresh while we process your order.</p>
        </div>
      `
      document.body.appendChild(overlay)
    } else {
      button.disabled = false
      button.classList.remove('opacity-75', 'cursor-not-allowed')
      
      // Restore original text
      if (button.dataset.originalText) {
        button.textContent = button.dataset.originalText
      }
      
      // Remove loading overlay
      const overlay = document.getElementById('loading-overlay')
      if (overlay) {
        overlay.remove()
      }
    }
  }
  
  /**
   * Scroll to top of checkout form
   */
  scrollToTop() {
    this.element.scrollIntoView({ behavior: 'smooth', block: 'start' })
  }
}