import { Controller } from "@hotwired/stimulus"
import iro from "@jaames/iro"

// Advanced color picker controller
export default class extends Controller {
  static targets = ["input", "preview", "saturation", "hue", "button", "picker"]
  static values = {
    color: String,
    format: { type: String, default: "hex" }
  }

  connect() {
    this.initColorPicker()
    this.togglePicker = this.togglePicker.bind(this)
    this.handleClickOutside = this.handleClickOutside.bind(this)
    
    // Initialize with the current value
    if (this.hasInputTarget && this.inputTarget.value) {
      this.colorValue = this.inputTarget.value
      this.updatePreview(this.colorValue)
    }
    
    // Close picker when clicking outside
    document.addEventListener("click", this.handleClickOutside)
  }

  disconnect() {
    document.removeEventListener("click", this.handleClickOutside)
  }

  initColorPicker() {
    if (!this.hasPickerTarget) return
    
    // Hide picker initially
    this.pickerTarget.classList.add("hidden")
    
    // Create color picker
    this.colorPicker = new iro.ColorPicker(this.pickerTarget, {
      width: 250,
      color: this.colorValue || "#ffffff",
      layout: [
        { 
          component: iro.ui.Box,
          options: { boxHeight: 200 }
        },
        { 
          component: iro.ui.Slider,
          options: { sliderType: "hue" }
        },
        { 
          component: iro.ui.Slider,
          options: { sliderType: "alpha" }
        }
      ]
    })

    // Update on color change
    this.colorPicker.on("color:change", color => {
      const colorStr = this.formatValue(color)
      if (this.hasInputTarget) {
        this.inputTarget.value = colorStr
        this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
      }
      this.updatePreview(colorStr)
    })
  }

  formatValue(color) {
    switch(this.formatValue?.toLowerCase()) {
      case "rgb":
        return color.rgbString
      case "rgba":
        return color.rgbaString
      case "hsl":
        return color.hslString
      case "hsla":
        return color.hslaString
      default:
        return color.hexString
    }
  }

  updatePreview(color) {
    if (this.hasPreviewTarget) {
      this.previewTarget.style.backgroundColor = color
    }
  }

  togglePicker(event) {
    event.preventDefault()
    event.stopPropagation()
    
    this.pickerTarget.classList.toggle("hidden")
    
    if (!this.pickerTarget.classList.contains("hidden")) {
      // If opening, update picker with current value
      if (this.hasInputTarget && this.inputTarget.value) {
        this.colorPicker.color.set(this.inputTarget.value)
      }
    }
  }

  handleClickOutside(event) {
    if (this.hasPickerTarget && 
        !this.pickerTarget.contains(event.target) && 
        (!this.hasButtonTarget || !this.buttonTarget.contains(event.target))) {
      this.pickerTarget.classList.add("hidden")
    }
  }

  colorChanged() {
    if (this.hasInputTarget && this.colorPicker) {
      this.colorPicker.color.set(this.inputTarget.value)
    }
    if (this.hasInputTarget) {
      this.updatePreview(this.inputTarget.value)
    }
  }
}