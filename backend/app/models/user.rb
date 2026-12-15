require "uri"

class User < ApplicationRecord
  has_secure_password

  has_many :memberships, dependent: :restrict_with_exception
  has_many :cooperatives, through: :memberships
  has_many :api_sessions, dependent: :delete_all

  before_validation :normalize_email

  validates :email, presence: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: { case_sensitive: false }
  validates :full_name, presence: true, length: { maximum: 160 }
  validates :status, inclusion: { in: %w[active suspended] }

  def active?
    status == "active"
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
