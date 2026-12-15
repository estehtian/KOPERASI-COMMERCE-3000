module Api
  module V1
    class DashboardController < ApplicationController
      def show
        render json: {
          currency: "IDR",
          summary: {
            products: Product.count,
            low_stock: Product.where("stock <= ?", 5).count,
            inventory_value: Product.sum("price * stock")
          },
          recent_products: Product.order(created_at: :desc).limit(5).as_json(only: %i[id name sku price stock created_at])
        }
      end
    end
  end
end
