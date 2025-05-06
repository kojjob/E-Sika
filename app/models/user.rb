class User < ApplicationRecord
  has_secure_password
  
  # Validations
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 8 }, if: :password_required?
  validates :first_name, :last_name, presence: true, on: :update
  
  # Associations
  has_many :account_users, dependent: :destroy
  has_many :accounts, through: :account_users
  
  # Methods
  def full_name
    return email if first_name.blank? && last_name.blank?
    [first_name, last_name].compact.join(' ')
  end
  
  def admin_for?(account)
    account_users.find_by(account: account, role: 'admin').present?
  end
  
  def member_of?(account)
    account_users.where(account: account).exists?
  end
  
  def all_accounts
    @all_accounts ||= accounts.distinct.order(:name)
  end
  
  private
  
  def password_required?
    password_digest.nil? || password.present?
  end
end