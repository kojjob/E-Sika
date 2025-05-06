import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

// Controller for drag and drop functionality
export default class extends Controller {
  static targets = ["item", "container"]
  static values = {
    url: String,
    resourceName: String,
    positionField: { type: String, default: "position" }
  }

  connect() {
    this.initializeSortable()
  }

  initializeSortable() {
    if (!this.hasContainerTarget) return
    
    this.sortable = Sortable.create(this.containerTarget, {
      animation: 150,
      ghostClass: "bg-gray-100",
      handle: ".drag-handle",
      onEnd: this.onDragEnd.bind(this)
    })
  }

  onDragEnd(event) {
    const itemId = event.item.dataset.id
    const newPosition = event.newIndex
    const url = this.urlValue

    // Show animation for the moved item
    event.item.classList.add("bg-yellow-50")
    setTimeout(() => {
      event.item.classList.remove("bg-yellow-50")
    }, 1000)

    // Update the position via AJAX
    fetch(url, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content
      },
      body: JSON.stringify({
        [this.resourceNameValue]: {
          [this.positionFieldValue]: newPosition
        }
      })
    })
    .then(response => {
      if (!response.ok) throw new Error("Network response was not ok")
      this.showNotification("Order updated successfully")
    })
    .catch(error => {
      console.error("Error updating position:", error)
      this.showNotification("Failed to update order", "error")
      // Revert to original position if there's an error
      this.sortable.sort(Array.from(this.itemTargets).map(el => el.dataset.id))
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