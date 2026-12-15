require "digest"

module ApiAuthentication
  extend ActiveSupport::Concern

  included do
    attr_reader :current_user, :current_api_session
  end

  private

  def authenticate_user!
    token = request.authorization.to_s.match(/\ABearer\s+(.+)\z/i)&.captures&.first
    return unauthorized! if token.blank?

    digest = Digest::SHA256.hexdigest(token)
    session = ApiSession.includes(:user).valid_now.find_by(token_digest: digest)
    return unauthorized! unless session && session.user.active?

    @current_api_session = session
    @current_user = session.user
  end

  def unauthorized!
    render json: { error: "Autentikasi diperlukan" }, status: :unauthorized
  end
end
