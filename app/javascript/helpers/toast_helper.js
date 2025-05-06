/**
 * Toast notification helper
 *
 * This module provides a set of functions for displaying toast notifications
 * throughout the application. It uses the toast controller to show elegant,
 * interactive notifications with different types, titles, and behaviors.
 *
 * @module toast_helper
 *
 * @example Basic usage
 * import { showToast } from 'helpers/toast_helper'
 *
 * // Basic usage
 * showToast('Your message here')
 *
 * // With type
 * showToast('Operation successful', { type: 'success' })
 *
 * // With custom title
 * showToast('Please try again later', { type: 'error', title: 'Server Error' })
 *
 * // With custom auto-hide settings
 * showToast('This will stay until dismissed', { autoHide: false })
 * showToast('This will hide after 10 seconds', { autoHideDelay: 10000 })
 *
 * @example Using type-specific functions
 * import { showSuccessToast, showErrorToast } from 'helpers/toast_helper'
 *
 * // Show success toast
 * showSuccessToast('Operation completed successfully')
 *
 * // Show error toast
 * showErrorToast('An error occurred', { title: 'Server Error' })
 */

/**
 * Show a toast notification
 * @param {string} message - The message to display
 * @param {Object} options - Configuration options
 * @param {string} options.id - Optional unique ID for the toast (useful for updating existing toasts)
 * @param {string} options.type - Type of toast: 'success', 'error', 'warning', 'info'
 * @param {string} options.title - Optional title for the toast
 * @param {string} options.icon - Optional custom icon HTML
 * @param {boolean} options.autoHide - Whether to automatically hide the toast
 * @param {number} options.autoHideDelay - Delay in ms before hiding the toast
 * @returns {string|undefined} The toast ID if successful
 */
export function showToast(message, options = {}) {
  if (!message) {
    console.warn('Toast notification requires a message')
    return
  }

  try {
    const toastId = options.id || `toast-${Date.now()}-${Math.random().toString(36).substring(2, 11)}`

    const event = new CustomEvent('toast:show', {
      detail: {
        id: toastId,
        message,
        type: options.type || 'info',
        title: options.title,
        icon: options.icon,
        autoHide: options.autoHide,
        autoHideDelay: options.autoHideDelay
      }
    })

    document.dispatchEvent(event)
    return toastId
  } catch (error) {
    console.error('Error showing toast notification:', error)
  }
}

/**
 * Update an existing toast notification
 * @param {string} id - The ID of the toast to update
 * @param {string} message - The new message to display
 * @param {Object} options - Configuration options (see showToast)
 * @returns {string|undefined} The toast ID if successful
 */
export function updateToast(id, message, options = {}) {
  if (!id) {
    console.warn('Toast ID is required for updating')
    return showToast(message, options)
  }

  return showToast(message, { ...options, id })
}

/**
 * Hide a toast notification
 * @param {string} id - The ID of the toast to hide
 */
export function hideToast(id) {
  if (!id) {
    console.warn('Toast ID is required for hiding')
    return
  }

  try {
    const event = new CustomEvent('toast:hide', {
      detail: { id }
    })

    document.dispatchEvent(event)
  } catch (error) {
    console.error('Error hiding toast notification:', error)
  }
}

/**
 * Show a success toast notification
 * @param {string} message - The message to display
 * @param {Object} options - Additional options (see showToast)
 * @returns {string|undefined} The toast ID if successful
 */
export function showSuccessToast(message, options = {}) {
  return showToast(message, { ...options, type: 'success' })
}

/**
 * Show an error toast notification
 * @param {string} message - The message to display
 * @param {Object} options - Additional options (see showToast)
 * @returns {string|undefined} The toast ID if successful
 */
export function showErrorToast(message, options = {}) {
  return showToast(message, { ...options, type: 'error' })
}

/**
 * Show a warning toast notification
 * @param {string} message - The message to display
 * @param {Object} options - Additional options (see showToast)
 * @returns {string|undefined} The toast ID if successful
 */
export function showWarningToast(message, options = {}) {
  return showToast(message, { ...options, type: 'warning' })
}

/**
 * Show an info toast notification
 * @param {string} message - The message to display
 * @param {Object} options - Additional options (see showToast)
 * @returns {string|undefined} The toast ID if successful
 */
export function showInfoToast(message, options = {}) {
  return showToast(message, { ...options, type: 'info' })
}

/**
 * Show a loading toast notification that can be updated later
 * @param {string} message - The message to display
 * @param {Object} options - Additional options (see showToast)
 * @returns {Object} An object with methods to update or complete the loading toast
 */
export function showLoadingToast(message, options = {}) {
  const loadingIcon = `
    <svg class="animate-spin h-6 w-6 text-indigo-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
      <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
      <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
    </svg>
  `

  const toastId = showToast(message, {
    ...options,
    type: 'info',
    icon: loadingIcon,
    autoHide: false
  })

  return {
    /**
     * Update the loading toast with a new message
     * @param {string} newMessage - The new message to display
     * @param {Object} updateOptions - Additional options to update
     */
    update: (newMessage, updateOptions = {}) => {
      updateToast(toastId, newMessage, {
        ...options,
        ...updateOptions,
        type: 'info',
        icon: loadingIcon,
        autoHide: false
      })
    },

    /**
     * Complete the loading toast with a success message
     * @param {string} successMessage - The success message to display
     * @param {Object} completeOptions - Additional options for the success toast
     */
    success: (successMessage, completeOptions = {}) => {
      updateToast(toastId, successMessage, {
        ...options,
        ...completeOptions,
        type: 'success',
        autoHide: true
      })
    },

    /**
     * Complete the loading toast with an error message
     * @param {string} errorMessage - The error message to display
     * @param {Object} completeOptions - Additional options for the error toast
     */
    error: (errorMessage, completeOptions = {}) => {
      updateToast(toastId, errorMessage, {
        ...options,
        ...completeOptions,
        type: 'error',
        autoHide: true
      })
    },

    /**
     * Hide the loading toast
     */
    hide: () => {
      hideToast(toastId)
    },

    /**
     * Get the toast ID
     * @returns {string} The toast ID
     */
    getId: () => toastId
  }
}
