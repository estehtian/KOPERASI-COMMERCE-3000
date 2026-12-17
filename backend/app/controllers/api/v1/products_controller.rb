module Api
  module V1
    class ProductsController < ApplicationController
      include ApiAuthentication
      include CooperativeContext

      before_action :authenticate_user!
      before_action :set_current_cooperative!
      before_action -> { require_permission!(:catalog_read) }
      before_action -> { require_permission!(:catalog_manage) }, only: %i[create update destroy]
      before_action :set_product, only: %i[show update destroy]

      def index
        products = current_cooperative.products.order(created_at: :desc)
        products = products.where("name ILIKE ?", "%#{params[:q]}%") if params[:q].present?
        render json: products
      end

      def show
        render json: @product
      end

      def create
        product = current_cooperative.products.create!(product_params)
        render json: product, status: :created
      end

      def update
        @product.update!(product_params)
        render json: @product
      end

      def destroy
        @product.destroy!
        head :no_content
      end

      private

      def set_product
        @product = current_cooperative.products.find(params[:id])
      end

      def product_params
        params.require(:product).permit(:name, :sku, :price, :stock, :description)
      end
    end
  end
end
