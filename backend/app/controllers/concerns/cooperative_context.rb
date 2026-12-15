module CooperativeContext
  extend ActiveSupport::Concern

  included do
    attr_reader :current_cooperative, :current_membership
  end

  private

  def set_current_cooperative!
    cooperative_id = request.headers["X-Cooperative-Id"].to_s
    return forbidden!("Koperasi aktif wajib dipilih") if cooperative_id.blank?

    membership = current_user.memberships.includes(:cooperative).find_by(
      cooperative_id: cooperative_id,
      status: "active"
    )
    return forbidden!("Keanggotaan koperasi tidak aktif atau tidak ditemukan") unless membership
    return forbidden!("Koperasi sedang tidak aktif") unless membership.cooperative.status == "active"

    @current_membership = membership
    @current_cooperative = membership.cooperative
  end

  def require_roles!(*roles)
    forbidden!("Akses tidak diizinkan") unless current_membership && roles.include?(current_membership.role)
  end

  def forbidden!(message)
    render json: { error: message }, status: :forbidden
  end
end
