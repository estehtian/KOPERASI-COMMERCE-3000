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

  def can_manage_members?
    %w[owner admin].include?(role)
  end

  def can_manage_catalog?
    %w[owner admin manager].include?(role)
  end

  def can_operate_pos?
    %w[owner admin manager cashier].include?(role)
  end

  def can_view_finance?
    %w[owner admin auditor].include?(role)
  end
end
