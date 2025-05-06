import { Controller } from "@hotwired/stimulus"

/**
 * Toast notification controller for displaying elegant, interactive notifications
 *
 * This controller manages toast notifications throughout the application.
 * It handles different types of notifications (success, error, warning, info),
 * supports custom titles, auto-hiding, and provides a smooth user experience.
 *
 * @example Basic usage in layout
 * <div data-controller="toast" class="fixed inset-x-0 top-4 z-50 flex flex-col items-center space-y-4 sm:items-end sm:pr-6 pointer-events-none">
 *   <div data-toast-target="container" class="flex flex-col items-center space-y-2 sm:items-end"></div>
 * </div>
 *
 * @example Triggering a toast from JavaScript
 * document.dispatchEvent(new CustomEvent('toast:show', {
 *   detail: {
 *     message: "Operation successful",
 *     type: "success",
 *     title: "Success",
 *     autoHide: true,
 *     autoHideDelay: 5000
 *   }
 * }));
 */
export default class extends Controller {
  static targets = ["container"]
  static values = {
    autoHide: { type: Boolean, default: true },
    autoHideDelay: { type: Number, default: 5000 },
    maxToasts: { type: Number, default: 5 },
    position: { type: String, default: "top-right" }
  }

  /**
   * Initialize the controller
   */
  connect() {
    // Initialize toast storage
    this.toasts = []

    // Set up position classes
    this.updatePositionClasses()

    // Listen for custom toast events
    document.addEventListener("toast:show", this.showToastEvent.bind(this))

    // Handle theme changes
    this.handleThemeChanges()
  }

  /**
   * Clean up when controller disconnects
   */
  disconnect() {
    // Clean up event listeners
    document.removeEventListener("toast:show", this.showToastEvent.bind(this))

    // Clear any remaining timeouts
    this.toasts.forEach(toast => {
      if (toast.timeout) {
        clearTimeout(toast.timeout)
      }
    })
  }

  /**
   * Update position classes based on the position value
   */
  updatePositionClasses() {
    // Remove existing position classes
    this.element.classList.remove(
      "items-start", "items-center", "items-end",
      "justify-start", "justify-center", "justify-end"
    )

    // Add appropriate classes based on position
    switch (this.positionValue) {
      case "top-left":
        this.element.classList.add("items-start")
        break
      case "top-center":
        this.element.classList.add("items-center")
        break
      case "top-right":
        this.element.classList.add("items-end")
        break
      case "bottom-left":
        this.element.classList.add("items-start", "flex-col-reverse", "bottom-4", "top-auto")
        break
      case "bottom-center":
        this.element.classList.add("items-center", "flex-col-reverse", "bottom-4", "top-auto")
        break
      case "bottom-right":
        this.element.classList.add("items-end", "flex-col-reverse", "bottom-4", "top-auto")
        break
      default:
        this.element.classList.add("items-end") // Default to top-right
    }
  }

  /**
   * Handle theme changes (light/dark mode)
   */
  handleThemeChanges() {
    // Watch for dark mode changes if using a theme toggle
    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        if (mutation.attributeName === 'class' &&
            (document.documentElement.classList.contains('dark') ||
             document.body.classList.contains('dark'))) {
          // Update existing toasts for dark mode
          this.updateToastsForTheme()
        }
      })
    })

    // Observe both html and body for class changes
    observer.observe(document.documentElement, { attributes: true })
    observer.observe(document.body, { attributes: true })
  }

  /**
   * Update existing toasts for the current theme
   */
  updateToastsForTheme() {
    const isDarkMode = document.documentElement.classList.contains('dark') ||
                       document.body.classList.contains('dark')

    this.toasts.forEach(toast => {
      const toastElement = toast.element

      // Update background color
      if (isDarkMode) {
        toastElement.classList.remove('bg-white')
        toastElement.classList.add('bg-gray-800')

        // Update text colors
        const titleElement = toastElement.querySelector('.toast-title')
        const messageElement = toastElement.querySelector('.toast-message')

        if (titleElement) {
          titleElement.classList.remove('text-gray-900')
          titleElement.classList.add('text-white')
        }

        if (messageElement) {
          messageElement.classList.remove('text-gray-500')
          messageElement.classList.add('text-gray-300')
        }
      } else {
        toastElement.classList.remove('bg-gray-800')
        toastElement.classList.add('bg-white')

        // Update text colors
        const titleElement = toastElement.querySelector('.toast-title')
        const messageElement = toastElement.querySelector('.toast-message')

        if (titleElement) {
          titleElement.classList.remove('text-white')
          titleElement.classList.add('text-gray-900')
        }

        if (messageElement) {
          messageElement.classList.remove('text-gray-300')
          messageElement.classList.add('text-gray-500')
        }
      }
    })
  }

  /**
   * Handle toast:show event
   * @param {CustomEvent} event - The toast:show event
   */
  showToastEvent(event) {
    try {
      const { message, type, title, icon, autoHide, autoHideDelay, id } = event.detail

      if (!message) {
        console.warn("Toast notification requires a message")
        return
      }

      this.showToast(message, {
        id: id || null,
        type: type || "info",
        title: title,
        icon: icon,
        autoHide: autoHide !== undefined ? autoHide : this.autoHideValue,
        autoHideDelay: autoHideDelay || this.autoHideDelayValue
      })
    } catch (error) {
      console.error("Error showing toast notification:", error)
    }
  }

  /**
   * Show a toast notification
   * @param {string} message - The message to display
   * @param {Object} options - Configuration options
   */
  showToast(message, options = {}) {
    try {
      const type = options.type || "info"
      const title = options.title || this.getDefaultTitle(type)
      const icon = options.icon || this.getDefaultIcon(type)
      const autoHide = options.autoHide !== undefined ? options.autoHide : this.autoHideValue
      const autoHideDelay = options.autoHideDelay || this.autoHideDelayValue
      const id = options.id || `toast-${Date.now()}-${Math.random().toString(36).substring(2, 11)}`

      // Check if we already have a toast with this ID
      const existingToastIndex = this.toasts.findIndex(t => t.id === id)
      if (existingToastIndex !== -1) {
        // Update existing toast instead of creating a new one
        this.updateToast(id, message, type, title, icon, autoHide, autoHideDelay)
        return
      }

      // Create toast element
      const toastElement = this.createToastElement(id, message, type, title, icon, autoHide, autoHideDelay)

      // Add to container
      this.containerTarget.appendChild(toastElement)

      // Animate in
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          toastElement.classList.remove("translate-y-2", "opacity-0")
          toastElement.classList.add("translate-y-0", "opacity-100")

          // Start progress bar animation
          if (autoHide) {
            const progressBar = toastElement.querySelector('.progress-bar')
            if (progressBar) {
              progressBar.style.width = '0%'
            }
          }
        })
      })

      // Store reference to toast
      const toastTimeout = autoHide ? setTimeout(() => this.hideToast(id), autoHideDelay) : null
      this.toasts.push({
        id,
        element: toastElement,
        timeout: toastTimeout,
        type,
        createdAt: Date.now()
      })

      // Limit number of toasts
      this.limitToasts(this.maxToastsValue)

      // Dispatch event for other components to listen to
      this.element.dispatchEvent(new CustomEvent('toast:shown', {
        detail: { id, type, message }
      }))

      return id
    } catch (error) {
      console.error("Error creating toast:", error)
    }
  }

  /**
   * Update an existing toast
   * @param {string} id - The toast ID
   * @param {string} message - The new message
   * @param {string} type - The toast type
   * @param {string} title - The toast title
   * @param {string} icon - The toast icon HTML
   * @param {boolean} autoHide - Whether to auto-hide the toast
   * @param {number} autoHideDelay - Delay before hiding
   */
  updateToast(id, message, type, title, icon, autoHide, autoHideDelay) {
    const toastIndex = this.toasts.findIndex(t => t.id === id)
    if (toastIndex === -1) return

    const toast = this.toasts[toastIndex]
    const toastElement = toast.element

    // Update content
    const titleElement = toastElement.querySelector('.toast-title')
    const messageElement = toastElement.querySelector('.toast-message')
    const iconElement = toastElement.querySelector('.toast-icon')

    if (titleElement && title) {
      titleElement.textContent = title
    }

    if (messageElement) {
      messageElement.textContent = message
    }

    if (iconElement && icon) {
      iconElement.innerHTML = icon
    }

    // Update border class for type
    const borderClasses = ["border-green-500", "border-red-500", "border-yellow-500", "border-blue-500"]
    borderClasses.forEach(cls => {
      toastElement.classList.remove(cls)
    })
    toastElement.classList.add(this.getBorderClass(type))

    // Update timeout
    if (toast.timeout) {
      clearTimeout(toast.timeout)
    }

    toast.timeout = autoHide ? setTimeout(() => this.hideToast(id), autoHideDelay) : null
    toast.type = type

    // Update progress bar
    if (autoHide) {
      const progressBar = toastElement.querySelector('.progress-bar')
      if (progressBar) {
        const progressBarContainer = progressBar.parentNode
        progressBarContainer.innerHTML = ''
        progressBarContainer.innerHTML = this.createProgressBarHTML(type, autoHideDelay)

        requestAnimationFrame(() => {
          const newProgressBar = toastElement.querySelector('.progress-bar')
          if (newProgressBar) {
            newProgressBar.style.width = '0%'
          }
        })
      }
    }
  }

  /**
   * Hide a toast notification
   * @param {string} toastId - The ID of the toast to hide
   */
  hideToast(toastId) {
    try {
      const toastIndex = this.toasts.findIndex(t => t.id === toastId)
      if (toastIndex === -1) return

      const toast = this.toasts[toastIndex]
      const toastElement = toast.element

      // Animate out
      toastElement.classList.remove("translate-y-0", "opacity-100")
      toastElement.classList.add("translate-y-2", "opacity-0")

      // Remove after animation
      setTimeout(() => {
        try {
          if (toastElement.parentNode) {
            toastElement.parentNode.removeChild(toastElement)
          }

          // Clear timeout if exists
          if (toast.timeout) {
            clearTimeout(toast.timeout)
          }

          // Remove from array
          this.toasts.splice(toastIndex, 1)

          // Dispatch event for other components to listen to
          this.element.dispatchEvent(new CustomEvent('toast:hidden', {
            detail: { id: toastId }
          }))
        } catch (error) {
          console.error("Error removing toast element:", error)
        }
      }, 300)
    } catch (error) {
      console.error("Error hiding toast:", error)
    }
  }

  /**
   * Limit the number of visible toasts
   * @param {number} maxToasts - Maximum number of toasts to show
   */
  limitToasts(maxToasts = 5) {
    if (this.toasts.length > maxToasts) {
      // Sort by creation time (oldest first)
      const sortedToasts = [...this.toasts].sort((a, b) => a.createdAt - b.createdAt)

      // Get toasts to remove
      const toastsToRemove = sortedToasts.slice(0, sortedToasts.length - maxToasts)

      // Hide each toast
      toastsToRemove.forEach(toast => {
        this.hideToast(toast.id)
      })
    }
  }

  /**
   * Create a toast element
   * @param {string} id - The toast ID
   * @param {string} message - The message to display
   * @param {string} type - The toast type
   * @param {string} title - The toast title
   * @param {string} icon - The toast icon HTML
   * @param {boolean} autoHide - Whether to auto-hide the toast
   * @param {number} autoHideDelay - Delay before hiding
   * @returns {HTMLElement} The toast element
   */
  createToastElement(id, message, type, title, icon, autoHide, autoHideDelay) {
    const isDarkMode = document.documentElement.classList.contains('dark') ||
                       document.body.classList.contains('dark')

    const toast = document.createElement("div")
    toast.id = id
    toast.setAttribute("role", "alert")
    toast.setAttribute("aria-live", "assertive")
    toast.setAttribute("aria-atomic", "true")

    const bgColorClass = isDarkMode ? 'bg-gray-800' : 'bg-white'
    const titleColorClass = isDarkMode ? 'text-white' : 'text-gray-900'
    const messageColorClass = isDarkMode ? 'text-gray-300' : 'text-gray-500'
    const closeButtonBgClass = isDarkMode ? 'bg-gray-700' : 'bg-white'

    toast.className = `max-w-sm w-full ${bgColorClass} shadow-lg rounded-lg pointer-events-auto border-l-4 overflow-hidden mt-2 transform transition-all duration-300 ease-in-out translate-y-2 opacity-0 ${this.getBorderClass(type)}`

    toast.innerHTML = `
      <div class="p-4">
        <div class="flex items-start">
          <div class="flex-shrink-0 toast-icon">
            ${icon}
          </div>
          <div class="ml-3 w-0 flex-1">
            ${title ? `<p class="text-sm font-medium ${titleColorClass} toast-title">${title}</p>` : ''}
            <p class="mt-1 text-sm ${messageColorClass} toast-message">${message}</p>
          </div>
          <div class="ml-4 flex-shrink-0 flex">
            <button type="button"
                    class="${closeButtonBgClass} rounded-md inline-flex text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500"
                    data-action="toast#hideToast"
                    data-toast-id="${id}"
                    aria-label="Close">
              <span class="sr-only">Close</span>
              <svg class="h-5 w-5" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
                <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd" />
              </svg>
            </button>
          </div>
        </div>
        ${autoHide ? this.createProgressBarHTML(type, autoHideDelay) : ''}
      </div>
    `

    // Add event listener to close button
    const closeButton = toast.querySelector('[data-action="toast#hideToast"]')
    closeButton.addEventListener("click", () => this.hideToast(id))

    // Add event listener for keyboard accessibility
    toast.addEventListener("keydown", (event) => {
      if (event.key === "Escape") {
        this.hideToast(id)
      }
    })

    return toast
  }

  /**
   * Create HTML for progress bar
   * @param {string} type - The toast type
   * @param {number} autoHideDelay - Delay before hiding
   * @returns {string} HTML for progress bar
   */
  createProgressBarHTML(type, autoHideDelay) {
    return `
      <div class="w-full bg-gray-200 dark:bg-gray-700 h-1 mt-2">
        <div class="${this.getProgressBarClass(type)} h-1 progress-bar" style="width: 100%; transition: width ${autoHideDelay}ms linear;"></div>
      </div>
    `
  }

  /**
   * Get the border class for a toast type
   * @param {string} type - The toast type
   * @returns {string} The border class
   */
  getBorderClass(type) {
    const classes = {
      success: "border-green-500",
      error: "border-red-500",
      warning: "border-yellow-500",
      info: "border-blue-500"
    }
    return classes[type] || classes.info
  }

  /**
   * Get the progress bar class for a toast type
   * @param {string} type - The toast type
   * @returns {string} The progress bar class
   */
  getProgressBarClass(type) {
    const classes = {
      success: "bg-green-500",
      error: "bg-red-500",
      warning: "bg-yellow-500",
      info: "bg-blue-500"
    }
    return classes[type] || classes.info
  }

  /**
   * Get the default title for a toast type
   * @param {string} type - The toast type
   * @returns {string} The default title
   */
  getDefaultTitle(type) {
    const titles = {
      success: "Success",
      error: "Error",
      warning: "Warning",
      info: "Information"
    }
    return titles[type] || titles.info
  }

  /**
   * Get the default icon for a toast type
   * @param {string} type - The toast type
   * @returns {string} The default icon HTML
   */
  getDefaultIcon(type) {
    const icons = {
      success: `
        <svg class="h-6 w-6 text-green-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75L11.25 15 15 9.75M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
        </svg>
      `,
      error: `
        <svg class="h-6 w-6 text-red-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m9-.75a9 9 0 11-18 0 9 9 0 0118 0zm-9 3.75h.008v.008H12v-.008z" />
        </svg>
      `,
      warning: `
        <svg class="h-6 w-6 text-yellow-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126zM12 15.75h.007v.008H12v-.008z" />
        </svg>
      `,
      info: `
        <svg class="h-6 w-6 text-blue-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" d="M11.25 11.25l.041-.02a.75.75 0 011.063.852l-.708 2.836a.75.75 0 001.063.853l.041-.021M21 12a9 9 0 11-18 0 9 9 0 0118 0zm-9-3.75h.008v.008H12V8.25z" />
        </svg>
      `
    }
    return icons[type] || icons.info
  }
}
