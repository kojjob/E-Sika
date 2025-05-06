class Account < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  # Validations
  validates :name, presence: { message: "is required. Please enter a name for your store." }
  validates :subdomain, presence: { message: "is required. Please choose a URL for your store." }
  validates :subdomain, uniqueness: { message: "is already taken. Please choose a different URL for your store." }, if: -> { subdomain.present? }
  validates :subdomain, format: {
    with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/,
    message: "can only contain lowercase letters, numbers, and hyphens (no spaces or special characters)"
  }, if: -> { subdomain.present? }
  validates :subdomain, length: { minimum: 3, message: "must be at least 3 characters long" }, if: -> { subdomain.present? }
  validates :domain, uniqueness: { message: "is already registered. Please use a different domain." }, allow_blank: true
  validates :email, uniqueness: { message: "is already registered. Please use a different email address or sign in to your existing account." }

  # Associations
  has_many :account_users, dependent: :destroy
  has_many :users, through: :account_users
  has_many :product_categories, dependent: :destroy
  has_many :products, dependent: :destroy
  has_many :storefronts, dependent: :destroy
  has_many :payment_providers, dependent: :destroy
  has_many :shipping_zones, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :discounts, dependent: :destroy

  # Callbacks
  before_validation :normalize_subdomain

  private

  def normalize_subdomain
    self.subdomain = subdomain.to_s.downcase.gsub(/[^a-z0-9-]/, '').gsub(/^-|-$/, '')
  end
end