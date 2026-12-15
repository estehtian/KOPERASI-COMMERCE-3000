module Api
  module V1
    class HealthController < ApplicationController
      def show
        render json: { status: "ok", application: "FUTURE CORE 3000", time: Time.current.iso8601 }
      end
    end
  end
end
