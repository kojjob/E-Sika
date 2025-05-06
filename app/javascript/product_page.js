// Product Page JavaScript

// Initialize all product page functionality
document.addEventListener('turbo:load', function() {
  initImageGallery();
  initVariantSelector();
  initQuantitySelector();
  initTabsSystem();
  initReadMore();
  initShareModal();
  initWishlistButton();
});

// Image Gallery Functionality
function initImageGallery() {
  const mainImage = document.getElementById('main-product-image');
  const thumbnails = document.querySelectorAll('[data-thumbnail]');
  const fullscreenButton = document.getElementById('fullscreen-button');
  const imageModal = document.getElementById('image-modal');
  const modalImage = document.getElementById('modal-image');
  const closeModal = document.getElementById('close-modal');
  const prevButton = document.getElementById('prev-image');
  const nextButton = document.getElementById('next-image');
  
  if (!mainImage) return;
  
  let currentImageIndex = 0;
  const imageUrls = Array.from(thumbnails).map(thumb => thumb.dataset.src);
  
  // Thumbnail click handler
  thumbnails.forEach((thumbnail, index) => {
    thumbnail.addEventListener('click', () => {
      mainImage.src = thumbnail.dataset.src;
      currentImageIndex = index;
      
      // Update active thumbnail
      thumbnails.forEach(thumb => {
        thumb.parentElement.classList.remove('border-blue-500');
        thumb.parentElement.classList.add('border-transparent');
      });
      thumbnail.parentElement.classList.remove('border-transparent');
      thumbnail.parentElement.classList.add('border-blue-500');
    });
  });
  
  // Fullscreen functionality
  if (fullscreenButton && imageModal && modalImage && closeModal) {
    fullscreenButton.addEventListener('click', () => {
      modalImage.src = mainImage.src;
      imageModal.classList.remove('hidden');
      document.body.classList.add('overflow-hidden');
    });
    
    closeModal.addEventListener('click', () => {
      imageModal.classList.add('hidden');
      document.body.classList.remove('overflow-hidden');
    });
    
    // Close modal on escape key
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && !imageModal.classList.contains('hidden')) {
        imageModal.classList.add('hidden');
        document.body.classList.remove('overflow-hidden');
      }
    });
    
    // Navigation in fullscreen mode
    if (prevButton && nextButton && imageUrls.length > 1) {
      prevButton.addEventListener('click', () => {
        currentImageIndex = (currentImageIndex - 1 + imageUrls.length) % imageUrls.length;
        modalImage.src = imageUrls[currentImageIndex];
      });
      
      nextButton.addEventListener('click', () => {
        currentImageIndex = (currentImageIndex + 1) % imageUrls.length;
        modalImage.src = imageUrls[currentImageIndex];
      });
      
      // Arrow key navigation
      document.addEventListener('keydown', (e) => {
        if (imageModal.classList.contains('hidden')) return;
        
        if (e.key === 'ArrowLeft') {
          currentImageIndex = (currentImageIndex - 1 + imageUrls.length) % imageUrls.length;
          modalImage.src = imageUrls[currentImageIndex];
        } else if (e.key === 'ArrowRight') {
          currentImageIndex = (currentImageIndex + 1) % imageUrls.length;
          modalImage.src = imageUrls[currentImageIndex];
        }
      });
    }
  }
  
  // Image zoom effect
  const zoomContainer = document.querySelector('[data-zoom-target]');
  if (zoomContainer) {
    zoomContainer.addEventListener('mousemove', (e) => {
      const { left, top, width, height } = zoomContainer.getBoundingClientRect();
      const x = (e.clientX - left) / width;
      const y = (e.clientY - top) / height;
      
      mainImage.style.transformOrigin = `${x * 100}% ${y * 100}%`;
      mainImage.style.transform = 'scale(1.5)';
    });
    
    zoomContainer.addEventListener('mouseleave', () => {
      mainImage.style.transform = 'scale(1)';
    });
  }
}

// Variant Selector Functionality
function initVariantSelector() {
  const variantOptions = document.querySelectorAll('.variant-option');
  const variantIdInput = document.querySelector('input[name="variant_id"]');
  const addToCartButton = document.querySelector('#add-to-cart-form button[type="submit"]');
  
  if (!variantOptions.length || !variantIdInput) return;
  
  variantOptions.forEach(option => {
    option.addEventListener('click', () => {
      // Update selected variant
      variantOptions.forEach(opt => {
        opt.classList.remove('ring-2', 'ring-blue-500');
        opt.querySelector('.variant-check').classList.add('invisible');
        opt.querySelector('.variant-check').classList.remove('visible');
      });
      
      option.classList.add('ring-2', 'ring-blue-500');
      option.querySelector('.variant-check').classList.remove('invisible');
      option.querySelector('.variant-check').classList.add('visible');
      
      // Update hidden input
      variantIdInput.value = option.dataset.variantId;
      
      // Update price display
      const priceElement = document.querySelector('.text-3xl.font-semibold');
      const comparePriceElement = document.querySelector('.text-lg.text-gray-500.line-through');
      const discountElement = document.querySelector('.bg-red-50.px-2.py-1');
      
      if (priceElement) {
        const formatter = new Intl.NumberFormat('en-US', {
          style: 'currency',
          currency: 'USD'
        });
        
        priceElement.textContent = formatter.format(option.dataset.price);
        
        if (comparePriceElement && discountElement) {
          const comparePrice = parseFloat(option.dataset.comparePrice);
          const price = parseFloat(option.dataset.price);
          
          if (comparePrice && comparePrice > price) {
            comparePriceElement.textContent = formatter.format(comparePrice);
            comparePriceElement.classList.remove('hidden');
            
            const discountPercentage = Math.round(100 - (price / comparePrice * 100));
            discountElement.textContent = `${discountPercentage}% OFF`;
            discountElement.parentElement.classList.remove('hidden');
          } else {
            comparePriceElement.classList.add('hidden');
            discountElement.parentElement.classList.add('hidden');
          }
        }
      }
      
      // Update add to cart button state
      if (addToCartButton) {
        const inventory = parseInt(option.dataset.inventory);
        if (inventory <= 0) {
          addToCartButton.disabled = true;
          addToCartButton.classList.add('disabled:cursor-not-allowed', 'disabled:bg-gray-400');
        } else {
          addToCartButton.disabled = false;
          addToCartButton.classList.remove('disabled:cursor-not-allowed', 'disabled:bg-gray-400');
        }
      }
    });
  });
}

// Quantity Selector Functionality
function initQuantitySelector() {
  const decrementButtons = document.querySelectorAll('[data-action="decrement"]');
  const incrementButtons = document.querySelectorAll('[data-action="increment"]');
  const quantityInputs = document.querySelectorAll('input[name="quantity"]');
  
  decrementButtons.forEach((button, index) => {
    button.addEventListener('click', () => {
      const input = quantityInputs[index];
      const currentValue = parseInt(input.value);
      if (currentValue > parseInt(input.min)) {
        input.value = currentValue - 1;
      }
    });
  });
  
  incrementButtons.forEach((button, index) => {
    button.addEventListener('click', () => {
      const input = quantityInputs[index];
      const currentValue = parseInt(input.value);
      if (currentValue < parseInt(input.max)) {
        input.value = currentValue + 1;
      }
    });
  });
}

// Tabs System Functionality
function initTabsSystem() {
  const tabButtons = document.querySelectorAll('[role="tab"]');
  const tabPanels = document.querySelectorAll('[role="tabpanel"]');
  
  if (!tabButtons.length || !tabPanels.length) return;
  
  tabButtons.forEach(button => {
    button.addEventListener('click', () => {
      // Update tab buttons
      tabButtons.forEach(btn => {
        btn.setAttribute('aria-selected', 'false');
        btn.classList.remove('border-blue-500', 'text-blue-600');
        btn.classList.add('border-transparent', 'text-gray-500', 'hover:text-gray-700', 'hover:border-gray-300');
      });
      
      button.setAttribute('aria-selected', 'true');
      button.classList.remove('border-transparent', 'text-gray-500', 'hover:text-gray-700', 'hover:border-gray-300');
      button.classList.add('border-blue-500', 'text-blue-600');
      
      // Update tab panels
      const targetPanel = document.getElementById(button.getAttribute('aria-controls'));
      
      tabPanels.forEach(panel => {
        panel.classList.add('hidden');
      });
      
      targetPanel.classList.remove('hidden');
    });
  });
}

// Read More Functionality
function initReadMore() {
  const readMoreButton = document.getElementById('read-more-btn');
  const fullDescription = document.getElementById('full-description');
  
  if (!readMoreButton || !fullDescription) return;
  
  readMoreButton.addEventListener('click', () => {
    fullDescription.classList.toggle('hidden');
    readMoreButton.textContent = fullDescription.classList.contains('hidden') ? 'Read more' : 'Read less';
  });
}

// Share Modal Functionality
function initShareModal() {
  const shareButton = document.getElementById('share-button');
  const shareModal = document.getElementById('share-modal');
  const closeShareModal = document.getElementById('close-share-modal');
  const copyUrlButton = document.getElementById('copy-url-btn');
  const copyLinkButton = document.getElementById('copy-link-btn');
  const shareUrl = document.getElementById('share-url');
  
  if (!shareButton || !shareModal) return;
  
  shareButton.addEventListener('click', () => {
    shareModal.classList.remove('hidden');
    document.body.classList.add('overflow-hidden');
  });
  
  if (closeShareModal) {
    closeShareModal.addEventListener('click', () => {
      shareModal.classList.add('hidden');
      document.body.classList.remove('overflow-hidden');
    });
  }
  
  // Close modal on escape key
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !shareModal.classList.contains('hidden')) {
      shareModal.classList.add('hidden');
      document.body.classList.remove('overflow-hidden');
    }
  });
  
  // Copy URL functionality
  if (copyUrlButton && shareUrl) {
    copyUrlButton.addEventListener('click', () => {
      shareUrl.select();
      document.execCommand('copy');
      
      const originalText = copyUrlButton.textContent;
      copyUrlButton.textContent = 'Copied!';
      
      setTimeout(() => {
        copyUrlButton.textContent = originalText;
      }, 2000);
    });
  }
  
  // Copy Link button functionality
  if (copyLinkButton && shareUrl) {
    copyLinkButton.addEventListener('click', () => {
      shareUrl.select();
      document.execCommand('copy');
      
      const originalHTML = copyLinkButton.innerHTML;
      const originalText = copyLinkButton.querySelector('span').textContent;
      
      copyLinkButton.querySelector('span').textContent = 'Copied!';
      
      setTimeout(() => {
        copyLinkButton.querySelector('span').textContent = originalText;
      }, 2000);
    });
  }
}

// Wishlist Button Functionality
function initWishlistButton() {
  const wishlistButton = document.getElementById('wishlist-button');
  
  if (!wishlistButton) return;
  
  wishlistButton.addEventListener('click', () => {
    const icon = wishlistButton.querySelector('svg');
    
    if (icon.classList.contains('text-gray-400')) {
      icon.classList.remove('text-gray-400');
      icon.classList.add('text-red-500', 'fill-red-500');
      
      // Show toast notification
      showToast('Product added to wishlist');
    } else {
      icon.classList.add('text-gray-400');
      icon.classList.remove('text-red-500', 'fill-red-500');
      
      // Show toast notification
      showToast('Product removed from wishlist');
    }
  });
}

// Toast Notification Helper
function showToast(message) {
  // Create toast element if it doesn't exist
  let toast = document.getElementById('toast-notification');
  
  if (!toast) {
    toast = document.createElement('div');
    toast.id = 'toast-notification';
    toast.className = 'fixed bottom-4 right-4 bg-gray-800 text-white px-4 py-2 rounded-lg shadow-lg transform transition-transform duration-300 translate-y-full opacity-0';
    document.body.appendChild(toast);
  }
  
  // Set message and show toast
  toast.textContent = message;
  toast.classList.remove('translate-y-full', 'opacity-0');
  
  // Hide toast after 3 seconds
  setTimeout(() => {
    toast.classList.add('translate-y-full', 'opacity-0');
  }, 3000);
}
