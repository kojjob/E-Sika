import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="debug"
export default class extends Controller {
  connect() {
    console.log("Debug controller connected")
    
    // Add event listener for all links
    document.addEventListener('click', (event) => {
      if (event.target.tagName === 'A' || event.target.closest('a')) {
        const link = event.target.tagName === 'A' ? event.target : event.target.closest('a')
        console.log("Link clicked:", link.href)
      }
    })
    
    // Add event listener for turbo:click
    document.addEventListener('turbo:click', (event) => {
      console.log("Turbo click event:", event)
    })
    
    // Add event listener for turbo:before-visit
    document.addEventListener('turbo:before-visit', (event) => {
      console.log("Turbo before visit event:", event)
    })
    
    // Add event listener for turbo:visit
    document.addEventListener('turbo:visit', (event) => {
      console.log("Turbo visit event:", event)
    })
    
    // Add event listener for turbo:load
    document.addEventListener('turbo:load', (event) => {
      console.log("Turbo load event:", event)
    })
    
    // Add event listener for turbo:frame-load
    document.addEventListener('turbo:frame-load', (event) => {
      console.log("Turbo frame load event:", event)
    })
    
    // Add event listener for turbo:frame-render
    document.addEventListener('turbo:frame-render', (event) => {
      console.log("Turbo frame render event:", event)
    })
  }
}
