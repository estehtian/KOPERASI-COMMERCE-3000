module CooperativeContext
  extend ActiveSupport::Concern

  included do
    attr_reader :current_cooperative, :current_membership
    around_action :with_cooperative_database_transaction
  end

  private

  def with_cooperative_database_transaction
    ApplicationRecord.uncached do
      ApplicationRecord.transaction do
        @tenant_database_context_set = false
        yield
        TenantDatabaseContext.clear! if @tenant_database_context_set
      end
    end
  end

  def set_current_cooperative!
    cooperative_id = request.headers["X-Cooperative-Id"].to_s
    return forbidden!("Koperasi aktif wajib dipilih") if cooperative_id.blank?

    membership = current_user.memberships.includes(:cooperative).find_by(
      cooperative_id: cooperative_id,
      status: "active"
    )
    return forbidden!("Keanggotaan koperasi tidak aktif atau tidak ditemukan") unless membership
    return forbidden!("Koperasi sedang tidak aktif") unless membership.cooperative.status == "active"

    TenantDatabaseContext.set!(membership.cooperative_id)
    @tenant_database_context_set = true
    @current_membership = membership
    @current_cooperative = membership.cooperative
  end

  def require_permission!(permission)
    forbidden!("Akses tidak diizinkan") unless current_membership&.has_permission?(permission)
  end

  def forbidden!(message)
    render json: { error: message }, status: :forbidden
  end
end
