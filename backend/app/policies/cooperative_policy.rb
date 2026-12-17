class CooperativePolicy
  PERMISSIONS_BY_ROLE = {
    "owner" => %i[
      dashboard_read catalog_read catalog_manage members_manage inventory_manage
      pos_operate finance_read audit_read reports_read cooperative_admin
    ],
    "admin" => %i[
      dashboard_read catalog_read catalog_manage members_manage inventory_manage
      pos_operate finance_read audit_read reports_read cooperative_admin
    ],
    "manager" => %i[
      dashboard_read catalog_read catalog_manage inventory_manage pos_operate reports_read
    ],
    "cashier" => %i[dashboard_read catalog_read pos_operate],
    "warehouse" => %i[dashboard_read catalog_read inventory_manage],
    "auditor" => %i[dashboard_read catalog_read finance_read audit_read reports_read],
    "staff" => %i[catalog_read]
  }.transform_values(&:freeze).freeze

  def initialize(membership)
    @membership = membership
  end

  def allows?(permission)
    PERMISSIONS_BY_ROLE.fetch(@membership.role, []).include?(permission)
  end
end
