import { Controller } from "@hotwired/stimulus"

// Controller for live preview functionality
export default class extends Controller {
  static targets = ["preview", "form", "input"]
  static values = {
    previewUrl: String,
    debounceTime: { type: Number, default: 500 }
  }

  connect() {
    this.refreshPreview = this.debounce(this.refreshPreview.bind(this), this.debounceTimeValue)
    this.initialLoad()
  }

  initialLoad() {
    this.refreshPreview()
  }

  inputChanged() {
    this.refreshPreview()
  }

  refreshPreview() {
    if (!this.hasPreviewTarget) return

    // Show loading state
    this.previewTarget.classList.add("opacity-50")
    
    // Get form data
    const formData = new FormData(this.formTarget)
    
    // Create query string from form data
    const queryString = new URLSearchParams(formData).toString()
    const url = `${this.previewUrlValue}?${queryString}`
    
    // Fetch preview HTML
    fetch(url, {
      headers: {
        "Accept": "text/html",
        "X-Requested-With": "XMLHttpRequest"
      }
    })
    .then(response => response.text())
    .then(html => {
      this.previewTarget.innerHTML = html
      this.previewTarget.classList.remove("opacity-50")
    })
    .catch(error => {
      console.error("Error refreshing preview:", error)
      this.previewTarget.classList.remove("opacity-50")
      this.previewTarget.innerHTML = `<div class="p-4 bg-red-50 text-red-700 rounded">Error loading preview</div>`
    })
  }

  // Helper method to debounce frequent updates
  debounce(fn, wait) {
    let timeout
    return function(...args) {
      clearTimeout(timeout)
      timeout = setTimeout(() => fn.apply(this, args), wait)
    }
  }
}