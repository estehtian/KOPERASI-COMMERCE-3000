require "digest"

module Api
  module V1
    module Auth
      class SessionsController < ApplicationController
        def create
          user = User.find_by(email: params[:email].to_s.strip.downcase)
          unless user&.authenticate(params[:password].to_s) && user.active?
            return render json: { error: "Email atau kata sandi tidak valid" }, status: :unauthorized
          end

          raw_token = SecureRandom.urlsafe_base64(48)
          session = user.api_sessions.create!(
            token_digest: Digest::SHA256.hexdigest(raw_token),
            expires_at: 12.hours.from_now,
            user_agent: request.user_agent.to_s.first(500),
            ip_address: request.remote_ip
          )
          user.update_column(:last_sign_in_at, Time.current)

          render json: {
            token: raw_token,
            token_type: "Bearer",
            expires_at: session.expires_at.iso8601,
            user: { id: user.id, email: user.email, full_name: user.full_name },
            cooperatives: user.memberships
              .includes(:cooperative)
              .where(status: "active", cooperatives: { status: "active" })
              .map { |membership|
                {
                  id: membership.cooperative_id,
                  name: membership.cooperative.name,
                  role: membership.role
                }
              }
          }, status: :created
        end

        def destroy
          token = request.authorization.to_s.match(/\ABearer\s+(.+)\z/i)&.captures&.first
          if token.present?
            ApiSession.find_by(token_digest: Digest::SHA256.hexdigest(token))&.revoke!
          end
          head :no_content
        end
      end
    end
  end
end
