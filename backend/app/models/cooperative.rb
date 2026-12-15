class Cooperative < ApplicationRecord
  has_many :memberships, dependent: :restrict_with_exception
  has_many :users, through: :memberships
  has_many :products, dependent: :restrict_with_exception

  validates :name, presence: true, length: { maximum: 160 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :status, inclusion: { in: %w[active suspended] }
end
