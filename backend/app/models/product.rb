class Product < ApplicationRecord
  belongs_to :cooperative, optional: true

  validates :name, presence: true, length: { maximum: 160 }
  validates :sku, presence: true, uniqueness: { scope: :cooperative_id }, length: { maximum: 64 }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
