module Api
  module V1
    class DashboardController < ApplicationController
      include ApiAuthentication
      include CooperativeContext

      before_action :authenticate_user!
      before_action :set_current_cooperative!
      before_action -> { require_permission!(:dashboard_read) }

      def show
        products = current_cooperative.products
        render json: {
          currency: "IDR",
          cooperative: { id: current_cooperative.id, name: current_cooperative.name },
          summary: {
            products: products.count,
            low_stock: products.where("stock <= ?", 5).count,
            inventory_value: products.sum("price * stock")
          },
          recent_products: products.order(created_at: :desc).limit(5).as_json(only: %i[id name sku price stock created_at])
        }
      end
    end
  end
end
