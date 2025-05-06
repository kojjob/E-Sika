import { Controller } from "@hotwired/stimulus"

// Advanced data table with sorting, filtering, and pagination
export default class extends Controller {
  static targets = ["table", "searchInput", "pagination", "perPage", "sortButton", "filterButton", "row", "bulkAction", "selectAll", "checkbox"]
  static values = {
    url: String,
    perPage: { type: Number, default: 10 },
    currentPage: { type: Number, default: 1 }
  }

  connect() {
    this.params = new URLSearchParams(window.location.search)
    this.initSortState()
    this.initFilterState()
    this.bindSelectAll()
  }

  initSortState() {
    this.sortField = this.params.get("sort") || null
    this.sortDirection = this.params.get("direction") || "asc"
    
    // Update sort button UI
    if (this.sortField) {
      const button = this.sortButtonTargets.find(el => el.dataset.field === this.sortField)
      if (button) {
        button.dataset.direction = this.sortDirection
        this.updateSortButtonUI(button)
      }
    }
  }

  initFilterState() {
    this.filters = {}
    
    // Set initial values from URL params
    this.filterButtonTargets.forEach(button => {
      const field = button.dataset.field
      const value = this.params.get(`filter[${field}]`)
      if (value) {
        this.filters[field] = value
        this.updateFilterButtonUI(button, value)
      }
    })
    
    // Set search input value
    if (this.hasSearchInputTarget) {
      this.searchInputTarget.value = this.params.get("query") || ""
    }
  }

  bindSelectAll() {
    if (this.hasSelectAllTarget && this.hasCheckboxTarget) {
      this.selectAllTarget.addEventListener("change", () => {
        const checked = this.selectAllTarget.checked
        this.checkboxTargets.forEach(checkbox => {
          checkbox.checked = checked
        })
        this.updateBulkActionState()
      })
    }
  }

  // Search functionality
  search() {
    if (!this.hasSearchInputTarget) return
    
    clearTimeout(this.searchTimeout)
    
    this.searchTimeout = setTimeout(() => {
      const query = this.searchInputTarget.value.trim()
      this.params.set("query", query)
      this.params.set("page", "1") // Reset to first page on search
      this.refreshTable()
    }, 300) // Debounce search
  }

  // Sort functionality
  sort(event) {
    const button = event.currentTarget
    const field = button.dataset.field
    let direction = button.dataset.direction || "asc"
    
    // Toggle sort direction
    if (this.sortField === field) {
      direction = direction === "asc" ? "desc" : "asc"
    } else {
      direction = "asc"
    }
    
    this.sortField = field
    this.sortDirection = direction
    button.dataset.direction = direction
    
    // Update all sort buttons UI
    this.sortButtonTargets.forEach(b => {
      if (b === button) {
        this.updateSortButtonUI(b)
      } else {
        b.querySelector(".sort-indicator")?.remove()
        b.dataset.direction = ""
      }
    })
    
    // Update URL params
    this.params.set("sort", field)
    this.params.set("direction", direction)
    this.params.set("page", "1") // Reset to first page on sort change
    this.refreshTable()
  }

  updateSortButtonUI(button) {
    // Remove existing indicators
    button.querySelector(".sort-indicator")?.remove()
    
    // Add new indicator
    const indicator = document.createElement("span")
    indicator.classList.add("sort-indicator", "ml-1")
    indicator.innerHTML = button.dataset.direction === "asc" 
      ? '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 15l7-7 7 7"></path></svg>'
      : '<svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path></svg>'
    
    button.appendChild(indicator)
  }

  // Filter functionality
  filter(event) {
    const button = event.currentTarget
    const field = button.dataset.field
    const value = button.dataset.value
    
    if (this.filters[field] === value) {
      // Remove filter if already applied
      delete this.filters[field]
      this.params.delete(`filter[${field}]`)
      button.classList.remove("bg-blue-500", "text-white")
      button.classList.add("bg-gray-100", "text-gray-700")
    } else {
      // Apply new filter
      this.filters[field] = value
      this.params.set(`filter[${field}]`, value)
      
      // Update UI for all filter buttons in this group
      this.filterButtonTargets
        .filter(b => b.dataset.field === field)
        .forEach(b => {
          if (b === button) {
            this.updateFilterButtonUI(b, value)
          } else {
            b.classList.remove("bg-blue-500", "text-white")
            b.classList.add("bg-gray-100", "text-gray-700")
          }
        })
    }
    
    this.params.set("page", "1") // Reset to first page on filter change
    this.refreshTable()
  }

  updateFilterButtonUI(button, value) {
    button.classList.remove("bg-gray-100", "text-gray-700")
    button.classList.add("bg-blue-500", "text-white")
  }

  // Pagination functionality
  changePage(event) {
    const page = event.currentTarget.dataset.page
    this.params.set("page", page)
    this.refreshTable()
    
    // Update current page value
    this.currentPageValue = parseInt(page)
  }

  changePerPage(event) {
    const perPage = event.currentTarget.value
    this.params.set("per_page", perPage)
    this.params.set("page", "1") // Reset to first page when changing items per page
    this.refreshTable()
    
    // Update per page value
    this.perPageValue = parseInt(perPage)
  }

  // Checkbox selection
  toggleSelection() {
    this.updateBulkActionState()
    
    // Check if all are selected
    const allSelected = this.checkboxTargets.every(checkbox => checkbox.checked)
    if (this.hasSelectAllTarget) {
      this.selectAllTarget.checked = allSelected
    }
  }

  updateBulkActionState() {
    const hasSelection = this.checkboxTargets.some(checkbox => checkbox.checked)
    
    // Enable/disable bulk actions
    if (this.hasBulkActionTarget) {
      this.bulkActionTargets.forEach(action => {
        action.disabled = !hasSelection
        action.classList.toggle("opacity-50", !hasSelection)
        action.classList.toggle("cursor-not-allowed", !hasSelection)
      })
    }
  }

  // Perform bulk action
  executeBulkAction(event) {
    event.preventDefault()
    
    const action = event.currentTarget.dataset.action
    const selectedIds = this.checkboxTargets
      .filter(checkbox => checkbox.checked)
      .map(checkbox => checkbox.value)
    
    if (selectedIds.length === 0) return
    
    // Confirm action if needed
    if (event.currentTarget.dataset.confirm) {
      if (!confirm(event.currentTarget.dataset.confirm)) {
        return
      }
    }
    
    // Submit form with selected IDs and action
    const form = document.createElement("form")
    form.method = "POST"
    form.action = event.currentTarget.dataset.url
    form.style.display = "none"
    
    // Add CSRF token
    const csrfToken = document.querySelector("meta[name='csrf-token']").content
    const csrfInput = document.createElement("input")
    csrfInput.type = "hidden"
    csrfInput.name = "authenticity_token"
    csrfInput.value = csrfToken
    form.appendChild(csrfInput)
    
    // Add selected IDs
    selectedIds.forEach(id => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = "ids[]"
      input.value = id
      form.appendChild(input)
    })
    
    // Add action
    const actionInput = document.createElement("input")
    actionInput.type = "hidden"
    actionInput.name = "bulk_action"
    actionInput.value = action
    form.appendChild(actionInput)
    
    // Submit form
    document.body.appendChild(form)
    form.submit()
  }

  // Refresh table data
  refreshTable() {
    const url = `${this.urlValue}?${this.params.toString()}`
    
    fetch(url, {
      headers: {
        "Accept": "text/html",
        "X-Requested-With": "XMLHttpRequest"
      }
    })
    .then(response => response.text())
    .then(html => {
      // Replace table with new content
      if (this.hasTableTarget) {
        const tempContainer = document.createElement("div")
        tempContainer.innerHTML = html
        
        const newTable = tempContainer.querySelector("[data-data-table-target='table']")
        if (newTable) {
          this.tableTarget.innerHTML = newTable.innerHTML
        }
      }
      
      // Update pagination if exists
      if (this.hasPaginationTarget) {
        const newPagination = tempContainer.querySelector("[data-data-table-target='pagination']")
        if (newPagination) {
          this.paginationTarget.innerHTML = newPagination.innerHTML
        }
      }
      
      // Update URL without page refresh
      const newUrl = `${window.location.pathname}?${this.params.toString()}`
      window.history.pushState({}, "", newUrl)
      
      // Reset checkbox UI
      if (this.hasSelectAllTarget) {
        this.selectAllTarget.checked = false
      }
      this.updateBulkActionState()
    })
    .catch(error => {
      console.error("Error refreshing table:", error)
    })
  }

  // Row actions
  rowClicked(event) {
    // Don't trigger when clicking checkboxes or buttons
    if (event.target.closest("input[type='checkbox']") || 
        event.target.closest("button") ||
        event.target.closest("a") ||
        event.target.closest(".no-row-click")) {
      return
    }
    
    const url = event.currentTarget.dataset.url
    if (url) {
      window.location.href = url
    }
  }

  resetFilters(event) {
    event.preventDefault()
    
    // Clear all filters
    this.filterButtonTargets.forEach(button => {
      button.classList.remove("bg-blue-500", "text-white")
      button.classList.add("bg-gray-100", "text-gray-700")
    })
    
    // Clear search
    if (this.hasSearchInputTarget) {
      this.searchInputTarget.value = ""
    }
    
    // Reset sort
    this.sortButtonTargets.forEach(button => {
      button.querySelector(".sort-indicator")?.remove()
      button.dataset.direction = ""
    })
    
    // Reset URL params (keep per_page)
    const perPage = this.params.get("per_page")
    this.params = new URLSearchParams()
    if (perPage) {
      this.params.set("per_page", perPage)
    }
    
    this.refreshTable()
  }
}