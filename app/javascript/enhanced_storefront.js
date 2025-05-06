
document.addEventListener('turbo:load', function() {
  initEnhancedHeader();
  initProductCards();
  initHeroAnimations();
  initProductGallery();
  initBackToTop();
  initQuantitySelector();
  initWishlistButtons();
  initMobileMenu();
  initSearchAutocomplete();
  initLazyLoading();
  initAnimatedCounters();
});

// Enhanced Header
function initEnhancedHeader() {
  const header = document.querySelector('.enhanced-header');
  if (!header) return;

  // Add scroll event to change header appearance
  window.addEventListener('scroll', function() {
    if (window.scrollY > 50) {
      header.classList.add('scrolled');
    } else {
      header.classList.remove('scrolled');
    }
  });

  // Initialize dropdown menus
  const dropdownTriggers = document.querySelectorAll('[data-dropdown-toggle]');
  dropdownTriggers.forEach(trigger => {
    const dropdownId = trigger.getAttribute('data-dropdown-toggle');
    const dropdown = document.getElementById(dropdownId);
    
    if (!dropdown) return;
    
    trigger.addEventListener('mouseenter', () => {
      dropdown.classList.remove('hidden');
      dropdown.classList.add('block');
    });
    
    const dropdownContainer = trigger.closest('.dropdown-container');
    if (dropdownContainer) {
      dropdownContainer.addEventListener('mouseleave', () => {
        dropdown.classList.remove('block');
        dropdown.classList.add('hidden');
      });
    }
  });
}

// Product Cards Animation
function initProductCards() {
  const productCards = document.querySelectorAll('.product-card');
  if (productCards.length === 0) return;

  // Add animation when cards come into view
  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('animate-fadeIn');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.1 });
    
    productCards.forEach(card => {
      observer.observe(card);
    });
  } else {
    // Fallback for browsers that don't support IntersectionObserver
    productCards.forEach(card => {
      card.classList.add('animate-fadeIn');
    });
  }

  // Quick view functionality
  const quickViewButtons = document.querySelectorAll('.quick-view-button');
  quickViewButtons.forEach(button => {
    button.addEventListener('click', (e) => {
      e.preventDefault();
      const productId = button.getAttribute('data-product-id');
      
      // Show loading state
      button.innerHTML = '<svg class="animate-spin h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"><circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle><path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path></svg>';
      
      // Fetch product details via AJAX
      fetch(`/products/${productId}/quick_view`)
        .then(response => response.text())
        .then(html => {
          // Reset button
          button.innerHTML = 'Quick View';
          
          // Show modal with product details
          const modal = document.getElementById('quick-view-modal');
          const modalContent = document.getElementById('quick-view-content');
          
          if (modal && modalContent) {
            modalContent.innerHTML = html;
            modal.classList.remove('hidden');
            
            // Initialize gallery in quick view
            initProductGallery(modalContent);
          }
        })
        .catch(error => {
          console.error('Error loading quick view:', error);
          button.innerHTML = 'Quick View';
        });
    });
  });
}

// Hero Section Animations
function initHeroAnimations() {
  const heroSection = document.querySelector('.hero-section');
  if (!heroSection) return;

  // Parallax effect on scroll
  window.addEventListener('scroll', () => {
    const scrollPosition = window.scrollY;
    const heroBackground = heroSection.querySelector('.hero-background');
    
    if (heroBackground) {
      heroBackground.style.transform = `translateY(${scrollPosition * 0.4}px) scale(1.05)`;
    }
  });

  // Animate hero elements
  const heroElements = heroSection.querySelectorAll('.animate-on-load');
  heroElements.forEach((element, index) => {
    setTimeout(() => {
      element.classList.add('animate-fadeIn');
    }, index * 200);
  });
}

// Product Gallery
function initProductGallery(container = document) {
  const gallery = container.querySelector('.product-gallery');
  if (!gallery) return;

  const mainImage = gallery.querySelector('.gallery-main-image');
  const thumbnails = gallery.querySelectorAll('.gallery-thumbnail');
  
  thumbnails.forEach(thumbnail => {
    thumbnail.addEventListener('click', () => {
      // Update main image
      if (mainImage) {
        mainImage.src = thumbnail.getAttribute('data-full-image');
        mainImage.srcset = thumbnail.getAttribute('data-full-image');
        
        // Update active thumbnail
        thumbnails.forEach(t => t.classList.remove('active'));
        thumbnail.classList.add('active');
      }
    });
  });

  // Image zoom functionality
  if (mainImage) {
    mainImage.addEventListener('mousemove', (e) => {
      const { left, top, width, height } = mainImage.getBoundingClientRect();
      const x = (e.clientX - left) / width * 100;
      const y = (e.clientY - top) / height * 100;
      
      mainImage.style.transformOrigin = `${x}% ${y}%`;
    });
    
    mainImage.addEventListener('mouseenter', () => {
      mainImage.style.transform = 'scale(1.5)';
    });
    
    mainImage.addEventListener('mouseleave', () => {
      mainImage.style.transform = 'scale(1)';
      mainImage.style.transformOrigin = 'center center';
    });
  }
}

// Back to Top Button
function initBackToTop() {
  const backToTopButton = document.querySelector('.back-to-top');
  if (!backToTopButton) return;

  window.addEventListener('scroll', () => {
    if (window.scrollY > 300) {
      backToTopButton.classList.add('visible');
    } else {
      backToTopButton.classList.remove('visible');
    }
  });

  backToTopButton.addEventListener('click', (e) => {
    e.preventDefault();
    window.scrollTo({
      top: 0,
      behavior: 'smooth'
    });
  });
}

// Quantity Selector
function initQuantitySelector() {
  const quantitySelectors = document.querySelectorAll('.quantity-selector');
  quantitySelectors.forEach(selector => {
    const decrementButton = selector.querySelector('[data-action="decrement"]');
    const incrementButton = selector.querySelector('[data-action="increment"]');
    const input = selector.querySelector('input[type="number"]');
    
    if (!decrementButton || !incrementButton || !input) return;
    
    decrementButton.addEventListener('click', () => {
      const currentValue = parseInt(input.value);
      if (currentValue > parseInt(input.min || 1)) {
        input.value = currentValue - 1;
        input.dispatchEvent(new Event('change'));
      }
    });
    
    incrementButton.addEventListener('click', () => {
      const currentValue = parseInt(input.value);
      const max = parseInt(input.max);
      if (!max || currentValue < max) {
        input.value = currentValue + 1;
        input.dispatchEvent(new Event('change'));
      }
    });
  });
}

// Wishlist Buttons
function initWishlistButtons() {
  const wishlistButtons = document.querySelectorAll('.wishlist-button');
  wishlistButtons.forEach(button => {
    button.addEventListener('click', (e) => {
      e.preventDefault();
      
      const productId = button.getAttribute('data-product-id');
      const icon = button.querySelector('svg');
      
      // Toggle wishlist state
      if (icon.classList.contains('text-gray-400')) {
        icon.classList.remove('text-gray-400');
        icon.classList.add('text-red-500', 'fill-red-500');
        
        // Show toast notification
        showToast('Product added to wishlist', 'success');
      } else {
        icon.classList.add('text-gray-400');
        icon.classList.remove('text-red-500', 'fill-red-500');
        
        // Show toast notification
        showToast('Product removed from wishlist', 'info');
      }
      
      // Send AJAX request to update wishlist
      fetch(`/wishlist/toggle/${productId}`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      }).catch(error => {
        console.error('Error updating wishlist:', error);
      });
    });
  });
}

// Mobile Menu
function initMobileMenu() {
  const mobileMenuButton = document.querySelector('[data-action="toggle-mobile-menu"]');
  const mobileMenu = document.getElementById('mobile-menu');
  
  if (!mobileMenuButton || !mobileMenu) return;
  
  mobileMenuButton.addEventListener('click', () => {
    if (mobileMenu.classList.contains('hidden')) {
      mobileMenu.classList.remove('hidden');
      mobileMenu.classList.add('mobile-menu-enter');
      document.body.style.overflow = 'hidden';
    } else {
      mobileMenu.classList.add('mobile-menu-leave');
      setTimeout(() => {
        mobileMenu.classList.add('hidden');
        mobileMenu.classList.remove('mobile-menu-leave');
        document.body.style.overflow = '';
      }, 300);
    }
  });
}

// Search Autocomplete
function initSearchAutocomplete() {
  const searchInput = document.querySelector('.search-input');
  const searchResults = document.querySelector('.search-results');
  
  if (!searchInput || !searchResults) return;
  
  let debounceTimer;
  
  searchInput.addEventListener('input', () => {
    clearTimeout(debounceTimer);
    
    if (searchInput.value.length < 2) {
      searchResults.classList.add('hidden');
      return;
    }
    
    debounceTimer = setTimeout(() => {
      // Show loading state
      searchResults.innerHTML = '<div class="p-4 text-center"><svg class="animate-spin h-5 w-5 mx-auto text-indigo-600" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"><circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle><path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path></svg></div>';
      searchResults.classList.remove('hidden');
      
      // Fetch search results
      fetch(`/search/autocomplete?q=${encodeURIComponent(searchInput.value)}`)
        .then(response => response.text())
        .then(html => {
          searchResults.innerHTML = html;
        })
        .catch(error => {
          console.error('Error fetching search results:', error);
          searchResults.innerHTML = '<div class="p-4 text-center text-red-500">Error loading results</div>';
        });
    }, 300);
  });
  
  // Hide search results when clicking outside
  document.addEventListener('click', (e) => {
    if (!searchInput.contains(e.target) && !searchResults.contains(e.target)) {
      searchResults.classList.add('hidden');
    }
  });
}

// Helper function to show toast notifications
function showToast(message, type = 'info') {
  const toast = document.createElement('div');
  toast.className = `fixed top-4 right-4 z-50 p-4 rounded-lg shadow-lg transform transition-all duration-300 ease-in-out translate-y-0 opacity-0 max-w-sm`;
  
  // Set background color based on type
  switch (type) {
    case 'success':
      toast.classList.add('bg-green-500', 'text-white');
      break;
    case 'error':
      toast.classList.add('bg-red-500', 'text-white');
      break;
    case 'warning':
      toast.classList.add('bg-yellow-500', 'text-white');
      break;
    default:
      toast.classList.add('bg-indigo-500', 'text-white');
  }
  
  toast.innerHTML = message;
  document.body.appendChild(toast);
  
  // Animate in
  setTimeout(() => {
    toast.classList.remove('translate-y-0', 'opacity-0');
    toast.classList.add('translate-y-4', 'opacity-100');
  }, 10);
  
  // Animate out after 3 seconds
  setTimeout(() => {
    toast.classList.remove('translate-y-4', 'opacity-100');
    toast.classList.add('-translate-y-4', 'opacity-0');
    
    setTimeout(() => {
      document.body.removeChild(toast);
    }, 300);
  }, 3000);
}
