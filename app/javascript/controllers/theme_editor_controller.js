import { Controller } from "@hotwired/stimulus"

// Theme editor controller for WYSIWYG customization
export default class extends Controller {
  static targets = ["sidebar", "panel", "content", "iframe", "device", "save", "reset"]
  static values = {
    previewUrl: String,
    saveUrl: String,
    deviceSizes: Object,
    currentSection: String
  }

  connect() {
    this.initDevicePreview()
    this.initSections()
    this.bindAutosave()
    
    // Auto-open first section
    if (this.hasPanelTarget && this.panelTargets.length > 0) {
      this.openSection({ currentTarget: this.panelTargets[0] })
    }
  }

  initDevicePreview() {
    this.deviceSizesValue = this.deviceSizesValue || {
      mobile: { width: "375px", height: "667px" },
      tablet: { width: "768px", height: "1024px" },
      desktop: { width: "100%", height: "100%" }
    }
  }

  initSections() {
    // Initialize sections with their corresponding panels
    this.sections = {}
    this.panelTargets.forEach(panel => {
      const sectionId = panel.dataset.section
      this.sections[sectionId] = panel
    })
  }

  bindAutosave() {
    // Auto-save on input change with debounce
    let timeout
    this.element.addEventListener("change", event => {
      if (timeout) clearTimeout(timeout)
      
      timeout = setTimeout(() => {
        if (this.hasSaveTarget) {
          this.saveTarget.classList.remove("opacity-0")
          this.saveTarget.textContent = "Saving..."
        }
        
        this.saveTheme()
      }, 1000)
    })
  }

  // Change device preview size
  changeDevice(event) {
    const device = event.currentTarget.dataset.device
    if (!device || !this.deviceSizesValue[device]) return
    
    const size = this.deviceSizesValue[device]
    if (this.hasIframeTarget) {
      this.iframeTarget.style.width = size.width
      this.iframeTarget.style.height = size.height
    }
    
    this.deviceTargets.forEach(el => {
      el.classList.remove("bg-blue-500", "text-white")
      el.classList.add("bg-gray-200", "text-gray-700")
    })
    
    event.currentTarget.classList.remove("bg-gray-200", "text-gray-700")
    event.currentTarget.classList.add("bg-blue-500", "text-white")
  }

  // Open a theme section panel
  openSection(event) {
    const panel = event.currentTarget
    const sectionId = panel.dataset.section
    
    if (!sectionId) return
    
    // Hide all content sections
    this.contentTargets.forEach(content => {
      content.classList.add("hidden")
    })
    
    // Show the clicked section's content
    const contentEl = this.element.querySelector(`[data-theme-editor-target="content"][data-section="${sectionId}"]`)
    if (contentEl) {
      contentEl.classList.remove("hidden")
    }
    
    // Update active panel state
    this.panelTargets.forEach(p => {
      p.classList.remove("bg-blue-50", "border-blue-500")
      p.classList.add("border-transparent")
    })
    
    panel.classList.add("bg-blue-50", "border-blue-500")
    panel.classList.remove("border-transparent")
    
    // Update current section
    this.currentSectionValue = sectionId
  }

  // Reset theme to default
  resetTheme(event) {
    if (confirm("Are you sure you want to reset the theme to default settings? This cannot be undone.")) {
      fetch(`${this.saveUrlValue}/reset`, {
        method: "POST",
        headers: {
          "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content
        }
      })
      .then(response => {
        if (!response.ok) throw new Error("Failed to reset theme")
        return response.json()
      })
      .then(data => {
        window.location.reload()
      })
      .catch(error => {
        console.error("Error resetting theme:", error)
        this.showNotification("Failed to reset theme", "error")
      })
    }
  }

  // Save theme settings
  saveTheme() {
    const form = this.element.querySelector("form")
    if (!form) return
    
    const formData = new FormData(form)
    
    fetch(this.saveUrlValue, {
      method: "POST",
      headers: {
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content,
        "Accept": "application/json"
      },
      body: formData
    })
    .then(response => {
      if (!response.ok) throw new Error("Failed to save theme")
      return response.json()
    })
    .then(data => {
      // Update preview iframe
      if (this.hasIframeTarget) {
        this.iframeTarget.src = this.iframeTarget.src
      }
      
      // Show success message
      if (this.hasSaveTarget) {
        this.saveTarget.textContent = "Saved!"
        setTimeout(() => {
          this.saveTarget.classList.add("opacity-0")
        }, 2000)
      }
    })
    .catch(error => {
      console.error("Error saving theme:", error)
      if (this.hasSaveTarget) {
        this.saveTarget.textContent = "Failed to save"
        this.saveTarget.classList.add("text-red-500")
        setTimeout(() => {
          this.saveTarget.classList.remove("text-red-500")
          this.saveTarget.classList.add("opacity-0")
        }, 3000)
      }
    })
  }

  showNotification(message, type = "success") {
    const event = new CustomEvent("notification", {
      bubbles: true,
      detail: { message, type }
    })
    this.element.dispatchEvent(event)
  }
}