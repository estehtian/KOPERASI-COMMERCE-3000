require "test_helper"

class Api::V1::Auth::SessionsControllerTest < ActionDispatch::IntegrationTest
  test "login issues a bearer token and lists active cooperatives" do
    user = User.create!(email: "owner@example.com", full_name: "Owner", password: "a-secure-password", password_confirmation: "a-secure-password")
    cooperative = Cooperative.create!(name: "Koperasi Satu", slug: "koperasi-satu")
    Membership.create!(user: user, cooperative: cooperative, role: "owner")

    post "/api/v1/auth/session", params: { email: user.email, password: "a-secure-password" }, as: :json

    assert_response :created
    assert response.parsed_body["token"].present?
    assert_equal cooperative.id, response.parsed_body.dig("cooperatives", 0, "id")
  end

  test "invalid credentials are rejected" do
    post "/api/v1/auth/session", params: { email: "missing@example.com", password: "wrong" }, as: :json
    assert_response :unauthorized
  end

  test "login does not list suspended cooperatives" do
    user = User.create!(email: "member@example.com", full_name: "Member", password: "a-secure-password", password_confirmation: "a-secure-password")
    cooperative = Cooperative.create!(name: "Koperasi Nonaktif", slug: "koperasi-nonaktif", status: "suspended")
    Membership.create!(user: user, cooperative: cooperative, role: "owner")

    post "/api/v1/auth/session", params: { email: user.email, password: "a-secure-password" }, as: :json

    assert_response :created
    assert_empty response.parsed_body["cooperatives"]
  end
end
