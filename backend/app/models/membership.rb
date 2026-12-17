class Membership < ApplicationRecord
  ROLES = %w[owner admin manager cashier warehouse staff auditor].freeze

  belongs_to :user
  belongs_to :cooperative

  validates :role, inclusion: { in: ROLES }
  validates :status, inclusion: { in: %w[active suspended] }
  validates :user_id, uniqueness: { scope: :cooperative_id }
  
  def active?
    status == "active"
  end

  def has_permission?(permission)
    active? && CooperativePolicy.new(self).allows?(permission)
  end

  def can_manage_members?
    has_permission?(:members_manage)
  end

  def can_manage_catalog?
    has_permission?(:catalog_manage)
  end

  def can_operate_pos?
    has_permission?(:pos_operate)
  end

  def can_view_finance?
    has_permission?(:finance_read)
  end
end
