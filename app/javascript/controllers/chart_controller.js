import { Controller } from "@hotwired/stimulus"
import Chart from "chart.js/auto"

// Chart controller for analytics
export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    type: String,
    data: Object,
    options: Object,
    url: String,
    refreshInterval: Number
  }

  connect() {
    this.initializeChart()
    
    // Set up auto-refresh if interval is specified
    if (this.hasRefreshIntervalValue && this.refreshIntervalValue > 0) {
      this.startRefreshing()
    }
  }

  disconnect() {
    this.stopRefreshing()
    if (this.chart) {
      this.chart.destroy()
    }
  }

  initializeChart() {
    if (!this.hasCanvasTarget) return
    
    // Set dark mode theme
    Chart.defaults.color = "#fff"
    Chart.defaults.borderColor = "rgba(255, 255, 255, 0.1)"
    
    const config = {
      type: this.typeValue || "line",
      data: this.hasDataValue ? this.dataValue : { datasets: [] },
      options: this.hasOptionsValue ? this.optionsValue : this.defaultOptions()
    }
    
    // Create chart
    this.chart = new Chart(this.canvasTarget, config)
    
    // Load data if URL provided
    if (this.hasUrlValue) {
      this.fetchData()
    }
  }

  defaultOptions() {
    return {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: {
          position: "top",
          labels: {
            usePointStyle: true,
            padding: 20,
            font: {
              size: 12
            }
          }
        },
        tooltip: {
          backgroundColor: "rgba(0, 0, 0, 0.8)",
          titleFont: {
            size: 14
          },
          bodyFont: {
            size: 13
          },
          padding: 15,
          cornerRadius: 6,
          usePointStyle: true
        }
      },
      scales: {
        x: {
          grid: {
            drawBorder: false,
            display: true
          },
          ticks: {
            padding: 10,
            font: {
              size: 12
            }
          }
        },
        y: {
          grid: {
            drawBorder: false,
            display: true
          },
          ticks: {
            padding: 10,
            font: {
              size: 12
            }
          },
          beginAtZero: true
        }
      },
      animation: {
        duration: 1000
      }
    }
  }

  fetchData() {
    fetch(this.urlValue, {
      headers: {
        "Accept": "application/json",
        "X-Requested-With": "XMLHttpRequest"
      }
    })
    .then(response => response.json())
    .then(data => {
      this.updateChart(data)
    })
    .catch(error => {
      console.error("Error fetching chart data:", error)
      this.showError()
    })
  }

  updateChart(data) {
    if (!this.chart) return
    
    // Update chart data
    this.chart.data = data
    
    // Apply custom colors
    if (data.datasets) {
      data.datasets.forEach((dataset, index) => {
        if (!dataset.backgroundColor) {
          const color = this.getColor(index)
          dataset.backgroundColor = this.hexToRgba(color, 0.2)
          dataset.borderColor = color
        }
      })
    }
    
    // Update and animate
    this.chart.update()
  }

  showError() {
    const context = this.canvasTarget.getContext("2d")
    context.clearRect(0, 0, this.canvasTarget.width, this.canvasTarget.height)
    context.fillStyle = "#f56565"
    context.font = "14px sans-serif"
    context.textAlign = "center"
    context.fillText("Failed to load chart data", this.canvasTarget.width / 2, this.canvasTarget.height / 2)
  }

  // Start auto-refresh
  startRefreshing() {
    this.refreshTimer = setInterval(() => {
      this.fetchData()
    }, this.refreshIntervalValue)
  }

  // Stop auto-refresh
  stopRefreshing() {
    if (this.refreshTimer) {
      clearInterval(this.refreshTimer)
    }
  }

  // Get color from predefined palette
  getColor(index) {
    const colors = [
      "#3b82f6", // blue
      "#ef4444", // red
      "#10b981", // green
      "#f59e0b", // amber
      "#8b5cf6", // purple
      "#ec4899", // pink
      "#06b6d4", // cyan
      "#84cc16", // lime
      "#f97316", // orange
      "#6366f1"  // indigo
    ]
    return colors[index % colors.length]
  }

  // Convert hex color to rgba
  hexToRgba(hex, alpha = 1) {
    const r = parseInt(hex.slice(1, 3), 16)
    const g = parseInt(hex.slice(3, 5), 16)
    const b = parseInt(hex.slice(5, 7), 16)
    return `rgba(${r}, ${g}, ${b}, ${alpha})`
  }

  // Force reload data
  reload() {
    if (this.hasUrlValue) {
      this.fetchData()
    }
  }
}