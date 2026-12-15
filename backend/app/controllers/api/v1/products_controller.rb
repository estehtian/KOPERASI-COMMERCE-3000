module Api
  module V1
    class ProductsController < ApplicationController
      before_action :set_product, only: %i[show update destroy]

      def index
        products = Product.order(created_at: :desc)
        products = products.where("name ILIKE ?", "%#{params[:q]}%") if params[:q].present?
        render json: products
      end

      def show
        render json: @product
      end

      def create
        product = Product.create!(product_params)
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
        @product = Product.find(params[:id])
      end

      def product_params
        params.require(:product).permit(:name, :sku, :price, :stock, :description)
      end
    end
  end
end
