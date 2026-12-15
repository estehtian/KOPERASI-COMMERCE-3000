class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Data tidak ditemukan" }, status: :not_found
  end

  rescue_from ActiveRecord::RecordInvalid do |error|
    render json: { error: "Validasi gagal", details: error.record.errors.full_messages }, status: :unprocessable_entity
  end
end
