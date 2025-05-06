import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="mobile-preview"
export default class extends Controller {
  static targets = ["frame", "toggleButton", "previewContainer"]
  
  connect() {
    console.log("Mobile preview controller connected")
  }
  
  toggle(event) {
    event.preventDefault()
    
    const container = this.previewContainerTarget
    container.classList.toggle('hidden')
    
    const button = this.toggleButtonTarget
    if (container.classList.contains('hidden')) {
      button.textContent = "Show Mobile Preview"
    } else {
      button.textContent = "Hide Mobile Preview"
      this.loadPreview()
    }
  }
  
  loadPreview() {
    const frame = this.frameTarget
    const storeUrl = frame.dataset.storeUrl
    
    // Only reload if the frame is empty
    if (!frame.src || frame.src === 'about:blank') {
      frame.src = storeUrl
    }
  }
}
