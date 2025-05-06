import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "input", "container", "image" ]

  connect() {
    // Initialize controller
  }

  showPreview() {
    const file = this.inputTarget.files[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (e) => {
        this.imageTarget.src = e.target.result
        this.containerTarget.classList.remove('hidden')
      }
      reader.readAsDataURL(file)
    }
  }

  clearPreview() {
    this.inputTarget.value = ''
    this.containerTarget.classList.add('hidden')
    this.imageTarget.src = ''
  }
}