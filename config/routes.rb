require_relative '../lib/user_constraint'

Rails.application.routes.draw do
  # Devise routes for accounts (main authentication)
  devise_for :accounts, controllers: {
    sessions: 'accounts/sessions',
    registrations: 'accounts/registrations',
    passwords: 'accounts/passwords'
  }

  # Skip all routes for views (not used)
  devise_for :views, skip: :all

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Public routes
  root to: redirect('/demo')

  # Performance testing route for Lighthouse
  get "lighthouse" => "lighthouse#index", as: :lighthouse_test

  # Legacy authentication routes (will be phased out)
  # Redirect legacy registration routes to Devise routes
  get '/registrations/new', to: redirect('/accounts/sign_up')
  post '/registrations', to: redirect('/accounts/sign_up')

  resources :sessions, only: [:new, :create, :destroy]
  resources :customers, only: [:new, :create]

  # Cart and Checkout
  resource :cart, only: [:show, :update, :destroy] do
    post 'add', on: :collection
    delete 'remove/:line_item_id', to: 'carts#remove', as: :remove_item
    patch 'update/:line_item_id', to: 'carts#update_item', as: :update_item
  end

  get 'checkout', to: 'checkout#index', as: :checkout
  post 'checkout/create_order', to: 'checkout#create_order', as: :create_order
  get 'checkout/confirmation/:id', to: 'checkout#confirmation', as: :order_confirmation
  get 'orders/:id', to: 'orders#show', as: :order
  get 'orders/:id/receipt', to: 'orders#receipt', as: :order_receipt

  # Checkout API endpoints
  get 'checkout/cart_update', to: 'checkout#cart_update', as: :cart_update
  post 'checkout/shipping_rates', to: 'checkout#shipping_rates', as: :shipping_rates
  post 'checkout/apply_coupon', to: 'checkout#apply_coupon', as: :apply_coupon

  # Account setup and management (redirecting to Devise registration)
  get '/accounts/new', to: redirect('/accounts/sign_up')
  post '/accounts', to: 'accounts/registrations#create'

  # Subdomain availability checker
  post '/accounts/check_subdomain', to: 'accounts/subdomains#check'

  # Authenticated routes
  # Using a namespace with authentication handled at the controller level
  namespace :admin do
    resources :dashboard, only: [:index]
    resources :accounts, only: [:index, :edit, :update]
    resources :users

    # Toast notification demo
    get 'toast_demo', to: 'toast_demo#index'

    # Product management
    resources :product_categories
    resources :products do
      member do
        patch :toggle_status
      end
      resources :product_variants
      resources :digital_assets, only: [:index, :new, :create, :destroy]
      resources :product_images, only: [:index, :new, :create, :destroy] do
        patch :reorder, on: :member
      end
    end

    # Store operations
    resources :storefronts do
      member do
        get :customize
        patch :update_theme
      end
    end
    resources :payment_providers
    resources :shipping_zones do
      resources :shipping_rates
    end
    resources :discounts

    # Order management
    resources :customers
    resources :orders do
      resources :fulfillments, only: [:new, :create, :edit, :update]
    end

    # Profile
    resource :profile, only: [:show, :edit, :update]

    # Settings
    get 'settings', to: 'settings#index', as: :settings
    get 'settings/seo', to: 'settings#seo', as: :settings_seo
    patch 'settings/seo', to: 'settings#update_seo', as: :update_settings_seo

    # Theme Settings
    get 'theme_settings', to: 'theme_settings#edit', as: :edit_theme_settings
    patch 'theme_settings', to: 'theme_settings#update', as: :theme_settings
  end

  # Admin routes catch-all for unauthenticated users
  get 'admin', to: redirect('/accounts/sign_in')
  get 'admin/*path', to: redirect('/accounts/sign_in')

  # Storefront routes - must be at the bottom to catch all other routes
  get 'stores', to: 'storefronts#index', as: :storefronts if Rails.env.development?

  # SEO files
  get 'sitemap.xml', to: 'sitemaps#show'
  get 'robots.txt', to: 'robots#show'

  # Storefront product routes
  get ':subdomain/products', to: 'products#index', as: :products
  get ':subdomain/products/:id', to: 'products#show', as: :product
  get ':subdomain/categories/:id', to: 'products#category', as: :category
  get ':subdomain/search', to: 'products#search', as: :search

  # Storefront catch-all route
  get ':subdomain', to: 'storefronts#show', as: :storefront
end
