import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="registration-form"
export default class extends Controller {
  static targets = [
    "subdomainField",
    "subdomainError",
    "subdomainSuccess",
    "subdomainSpinner",
    "emailField",
    "emailError",
    "passwordField",
    "passwordStrengthMeter",
    "passwordStrengthText",
    "passwordConfirmationField",
    "passwordConfirmationError",
    "termsCheckbox",
    "termsError",
    "form"
  ]

  connect() {
    // Initialize any necessary state
    this.checkTimeout = null
  }

  // Subdomain validation methods
  validateSubdomain() {
    const value = this.subdomainFieldTarget.value
    const sanitized = value.toLowerCase().replace(/[^a-z0-9-]/g, '')

    if (value !== sanitized) {
      this.subdomainFieldTarget.value = sanitized
      this.showSubdomainError("Only lowercase letters, numbers, and hyphens are allowed")
      return
    }

    // Check for leading/trailing hyphens
    if (sanitized.startsWith('-') || sanitized.endsWith('-')) {
      this.showSubdomainError("Subdomain cannot start or end with a hyphen")
      return
    }

    // Check minimum length
    if (sanitized.length > 0 && sanitized.length < 3) {
      this.showSubdomainError("Subdomain must be at least 3 characters long")
      return
    }

    // If we have a valid subdomain, check availability
    if (sanitized.length >= 3) {
      // Clear any previous timeout
      if (this.checkTimeout) {
        clearTimeout(this.checkTimeout)
      }

      // Set a new timeout to avoid too many requests
      this.checkTimeout = setTimeout(() => {
        this.checkSubdomainAvailability(sanitized)
      }, 500)
    } else {
      this.hideSubdomainMessages()
    }
  }

  checkSubdomainAvailability(subdomain) {
    // Show spinner
    this.subdomainSpinnerTarget.classList.remove('hidden')
    this.hideSubdomainMessages()

    fetch('/accounts/check_subdomain', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      },
      body: JSON.stringify({ subdomain: subdomain })
    })
    .then(response => response.json())
    .then(data => {
      this.subdomainSpinnerTarget.classList.add('hidden')

      if (data.available) {
        this.showSubdomainSuccess(data.message)
      } else {
        this.showSubdomainError(data.message)
      }
    })
    .catch(error => {
      this.subdomainSpinnerTarget.classList.add('hidden')
      console.error('Error checking subdomain:', error)
    })
  }

  showSubdomainError(message) {
    this.subdomainErrorTarget.textContent = message
    this.subdomainErrorTarget.style.display = 'block'
    this.subdomainSuccessTarget.style.display = 'none'
  }

  showSubdomainSuccess(message) {
    this.subdomainSuccessTarget.textContent = message
    this.subdomainSuccessTarget.style.display = 'block'
    this.subdomainErrorTarget.style.display = 'none'
  }

  hideSubdomainMessages() {
    this.subdomainErrorTarget.style.display = 'none'
    this.subdomainSuccessTarget.style.display = 'none'
  }

  // Password strength methods
  updatePasswordStrength() {
    const password = this.passwordFieldTarget.value
    const strength = this.calculatePasswordStrength(password)

    // Update the strength meter
    this.passwordStrengthMeterTarget.style.width = strength.score * 25 + '%'

    // Update color based on strength
    if (strength.score === 0) {
      this.passwordStrengthMeterTarget.style.backgroundColor = '#ef4444' // red-500
      this.passwordStrengthTextTarget.textContent = 'Password strength: Too weak'
    } else if (strength.score === 1) {
      this.passwordStrengthMeterTarget.style.backgroundColor = '#f97316' // orange-500
      this.passwordStrengthTextTarget.textContent = 'Password strength: Weak'
    } else if (strength.score === 2) {
      this.passwordStrengthMeterTarget.style.backgroundColor = '#eab308' // yellow-500
      this.passwordStrengthTextTarget.textContent = 'Password strength: Fair'
    } else if (strength.score === 3) {
      this.passwordStrengthMeterTarget.style.backgroundColor = '#84cc16' // lime-500
      this.passwordStrengthTextTarget.textContent = 'Password strength: Good'
    } else {
      this.passwordStrengthMeterTarget.style.backgroundColor = '#22c55e' // green-500
      this.passwordStrengthTextTarget.textContent = 'Password strength: Strong'
    }
  }

  calculatePasswordStrength(password) {
    let score = 0
    let feedback = []

    // Length check
    if (password.length < 8) {
      feedback.push('Password is too short')
    } else {
      score += 1
    }

    // Complexity checks
    if (password.match(/[A-Z]/)) score += 1
    if (password.match(/[0-9]/)) score += 1
    if (password.match(/[^A-Za-z0-9]/)) score += 1

    // Penalize for common patterns
    if (password.match(/^123/) || password.match(/password/i) || password.match(/qwerty/i)) {
      score = Math.max(0, score - 1)
      feedback.push('Avoid common patterns')
    }

    return {
      score: score,
      feedback: feedback
    }
  }

  // Email validation methods
  validateEmail() {
    const email = this.emailFieldTarget.value.trim()
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

    if (email === '') {
      this.showEmailError('Email address is required')
      return false
    } else if (!emailRegex.test(email)) {
      this.showEmailError('Please enter a valid email address')
      return false
    } else {
      this.hideEmailError()
      return true
    }
  }

  showEmailError(message) {
    this.emailErrorTarget.textContent = message
    this.emailErrorTarget.style.display = 'block'
  }

  hideEmailError() {
    this.emailErrorTarget.style.display = 'none'
  }

  // Password confirmation validation
  validatePasswordConfirmation() {
    if (!this.hasPasswordConfirmationFieldTarget) return true

    const password = this.passwordFieldTarget.value
    const confirmation = this.passwordConfirmationFieldTarget.value

    if (password !== confirmation) {
      this.passwordConfirmationErrorTarget.textContent = 'Passwords do not match'
      this.passwordConfirmationErrorTarget.style.display = 'block'
      return false
    } else {
      this.passwordConfirmationErrorTarget.style.display = 'none'
      return true
    }
  }

  // Terms validation methods
  validateTerms() {
    if (this.termsCheckboxTarget.checked) {
      this.termsErrorTarget.style.display = 'none'
      return true
    }
    return false
  }

  // Form submission validation
  validateForm(event) {
    let isValid = true

    // Validate subdomain
    const subdomainValue = this.subdomainFieldTarget.value
    if (subdomainValue.length < 3) {
      event.preventDefault()
      this.showSubdomainError("Subdomain must be at least 3 characters long")
      this.subdomainFieldTarget.focus()
      isValid = false
    } else if (subdomainValue.startsWith('-') || subdomainValue.endsWith('-')) {
      event.preventDefault()
      this.showSubdomainError("Subdomain cannot start or end with a hyphen")
      this.subdomainFieldTarget.focus()
      isValid = false
    } else if (this.subdomainErrorTarget.style.display === 'block') {
      event.preventDefault()
      this.subdomainFieldTarget.focus()
      isValid = false
    }

    // Validate email
    if (!this.validateEmail()) {
      event.preventDefault()
      this.emailFieldTarget.focus()
      isValid = false
    }

    // Validate password confirmation
    if (this.hasPasswordConfirmationFieldTarget && !this.validatePasswordConfirmation()) {
      event.preventDefault()
      this.passwordConfirmationFieldTarget.focus()
      isValid = false
    }

    // Validate terms
    if (!this.validateTerms()) {
      event.preventDefault()
      this.termsErrorTarget.style.display = 'block'
      this.termsCheckboxTarget.focus()
      isValid = false
    }

    return isValid
  }
}
