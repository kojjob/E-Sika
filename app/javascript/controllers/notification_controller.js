import { Controller } from "@hotwired/stimulus"

/**
 * Advanced notification controller for showing toast messages
 * 
 * Example usage with function call:
 * ```javascript
 * // Inside another Stimulus controller
 * this.dispatch("notification", { detail: { message: "Item saved", type: "success" } })
 * ```
 * 
 * Example usage with event listener in views:
 * ```html
 * <button data-action="click->your-controller#saveItem:prevent notification#show"
 *         data-notification-message-param="Item saved successfully"
 *         data-notification-type-param="success">
 *   Save
 * </button>
 * ```
 */
export default class extends Controller {
  static targets = ["container"]
  static values = {
    duration: { type: Number, default: 5000 },
    position: { type: String, default: "bottom-right" },
    limit: { type: Number, default: 5 }
  }

  initialize() {
    this.notifications = []
    this.notificationCount = 0
    
    // Bind the event listener method
    this.handleNotificationEvent = this.handleNotificationEvent.bind(this)
  }

  connect() {
    // Listen for notification events dispatched from other controllers
    document.addEventListener("notification", this.handleNotificationEvent)
  }

  disconnect() {
    document.removeEventListener("notification", this.handleNotificationEvent)
  }

  /**
   * Handle notification events from other controllers
   */
  handleNotificationEvent(event) {
    const { message, type, duration, action } = event.detail
    this.show(message, type, duration, action)
  }

  /**
   * Show a notification from a button click
   * @param {Event} event - The DOM event
   */
  show(event) {
    // Handle both function calls and DOM events
    let message, type, duration, action
    
    if (event instanceof Event) {
      // Called from a DOM event
      message = event.currentTarget.dataset.notificationMessageParam
      type = event.currentTarget.dataset.notificationTypeParam || "info"
      duration = parseInt(event.currentTarget.dataset.notificationDurationParam) || this.durationValue
      
      // Check for action button
      if (event.currentTarget.dataset.notificationActionTextParam) {
        action = {
          text: event.currentTarget.dataset.notificationActionTextParam,
          url: event.currentTarget.dataset.notificationActionUrlParam || "#",
          method: event.currentTarget.dataset.notificationActionMethodParam || "get"
        }
      }
    } else {
      // Called as a function
      message = arguments[0]
      type = arguments[1] || "info"
      duration = arguments[2] || this.durationValue
      action = arguments[3]
    }
    
    if (!message) return
    
    this.createNotification(message, type, duration, action)
  }

  /**
   * Create and show a notification
   */
  createNotification(message, type = "info", duration = this.durationValue, action = null) {
    const id = ++this.notificationCount
    
    // Enforce notification limit
    while (this.notifications.length >= this.limitValue) {
      this.removeNotification(this.notifications[0])
    }
    
    // Create notification element
    const notification = document.createElement("div")
    notification.id = `notification-${id}`
    notification.dataset.id = id
    notification.classList.add(
      "notification", 
      "max-w-sm", 
      "w-full", 
      "shadow-lg", 
      "rounded-lg", 
      "mt-2", 
      "pointer-events-auto",
      "transform",
      "transition-all",
      "duration-500",
      "translate-y-4",
      "opacity-0"
    )
    
    // Apply type-specific styling
    const typeStyles = this.getTypeStyles(type)
    notification.classList.add(...typeStyles.container)
    
    // Create content
    let html = `
      <div class="p-4">
        <div class="flex items-start">
          <div class="flex-shrink-0">
            ${typeStyles.icon}
          </div>
          <div class="ml-3 w-0 flex-1 pt-0.5">
            <p class="${typeStyles.text} text-sm font-medium">
              ${message}
            </p>
    `
    
    // Add action button if provided
    if (action && action.text) {
      const actionMethod = action.method.toLowerCase() === "delete" ? "data-turbo-method=\"delete\"" : ""
      html += `
        <div class="mt-3 flex space-x-4">
          <a href="${action.url}" ${actionMethod} class="${typeStyles.button} text-sm font-medium">
            ${action.text}
          </a>
        </div>
      `
    }
    
    html += `
          </div>
          <div class="ml-4 flex-shrink-0 flex">
            <button class="rounded-md inline-flex text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500" data-action="notification#dismiss" data-notification-id="${id}">
              <span class="sr-only">Close</span>
              <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>
        </div>
        <div class="progress-bar" style="--duration: ${duration}ms"></div>
      </div>
    `
    
    notification.innerHTML = html
    
    // Add notification to the DOM
    this.containerTarget.appendChild(notification)
    this.notifications.push(id)
    
    // Add progress bar animation
    const progressBar = notification.querySelector('.progress-bar')
    progressBar.classList.add(typeStyles.progressBar, 'animate-progress')
    
    // Trigger animation
    setTimeout(() => {
      notification.classList.remove('translate-y-4', 'opacity-0')
    }, 10)
    
    // Set auto-dismiss
    if (duration > 0) {
      setTimeout(() => {
        this.removeNotification(id)
      }, duration)
    }
    
    return id
  }

  /**
   * Dismiss a notification
   */
  dismiss(event) {
    const id = parseInt(event.currentTarget.dataset.notificationId)
    this.removeNotification(id)
  }

  /**
   * Remove a notification by ID
   */
  removeNotification(id) {
    const index = this.notifications.indexOf(id)
    if (index !== -1) {
      this.notifications.splice(index, 1)
    }
    
    const notification = document.getElementById(`notification-${id}`)
    if (!notification) return
    
    // Fade out animation
    notification.classList.add('opacity-0', 'translate-y-4')
    
    // Remove from DOM after animation
    setTimeout(() => {
      if (notification.parentNode) {
        notification.parentNode.removeChild(notification)
      }
    }, 500)
  }

  /**
   * Get type-specific styling
   */
  getTypeStyles(type) {
    const styles = {
      success: {
        container: ['bg-green-500'],
        text: 'text-white',
        button: 'bg-green-600 text-white hover:bg-green-700',
        progressBar: 'bg-green-600',
        icon: `
          <svg class="h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
        `
      },
      error: {
        container: ['bg-red-500'],
        text: 'text-white',
        button: 'bg-red-600 text-white hover:bg-red-700',
        progressBar: 'bg-red-600',
        icon: `
          <svg class="h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z" />
          </svg>
        `
      },
      warning: {
        container: ['bg-yellow-500'],
        text: 'text-white',
        button: 'bg-yellow-600 text-white hover:bg-yellow-700',
        progressBar: 'bg-yellow-600',
        icon: `
          <svg class="h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z" />
          </svg>
        `
      },
      info: {
        container: ['bg-blue-500'],
        text: 'text-white',
        button: 'bg-blue-600 text-white hover:bg-blue-700',
        progressBar: 'bg-blue-600',
        icon: `
          <svg class="h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
        `
      },
      dark: {
        container: ['bg-gray-800'],
        text: 'text-white',
        button: 'bg-gray-700 text-white hover:bg-gray-600',
        progressBar: 'bg-gray-700',
        icon: `
          <svg class="h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
        `
      }
    }
    
    return styles[type] || styles.info
  }
}