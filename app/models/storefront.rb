class Storefront < ApplicationRecord
  # Validations
  validates :name, presence: true
  validates :theme, presence: true
  validates :currency, presence: true
  validates :primary_locale, presence: true
  validates :timezone, presence: true

  # Associations
  belongs_to :account

  # Methods
  def settings_for(key, default = nil)
    settings.dig(key.to_s) || default
  end

  def update_settings(key, value)
    new_settings = settings.deep_dup
    new_settings[key.to_s] = value
    update(settings: new_settings)
  end

  def active?
    # Default to true if active is nil
    active.nil? ? true : active
  end
end