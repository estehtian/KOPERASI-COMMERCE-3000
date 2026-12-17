require "test_helper"

class Api::V1::ProductsTenantIsolationTest < ActionDispatch::IntegrationTest
  setup do
    @user_a = User.create!(email: "owner-a@example.com", full_name: "Owner A", password: "a-secure-password", password_confirmation: "a-secure-password")
    @user_b = User.create!(email: "owner-b@example.com", full_name: "Owner B", password: "a-secure-password", password_confirmation: "a-secure-password")
    @cooperative_a = Cooperative.create!(name: "Koperasi A", slug: "koperasi-a")
    @cooperative_b = Cooperative.create!(name: "Koperasi B", slug: "koperasi-b")
    Membership.create!(user: @user_a, cooperative: @cooperative_a, role: "owner")
    Membership.create!(user: @user_b, cooperative: @cooperative_b, role: "owner")
    @token_a = issue_token(@user_a)
    @token_b = issue_token(@user_b)
    @product_b = TenantDatabaseContext.with(@cooperative_b.id) do
      Product.create!(cooperative: @cooperative_b, name: "Produk B", sku: "B-001", price: 1000, stock: 1)
    end
  end

  test "cooperative A cannot list cooperative B products" do
    get "/api/v1/products", headers: tenant_headers(@token_a, @cooperative_a)
    assert_response :success
    assert_empty response.parsed_body.select { |row| row["id"] == @product_b.id }
  end

  test "dashboard totals are scoped to the selected cooperative" do
    get "/api/v1/dashboard", headers: tenant_headers(@token_a, @cooperative_a)
    assert_response :success
    assert_equal 0, response.parsed_body.dig("summary", "products")
    assert_equal @cooperative_a.id, response.parsed_body.dig("cooperative", "id")
  end

  test "product creation always assigns the verified cooperative" do
    post "/api/v1/products",
      params: { product: { name: "Produk A", sku: "A-001", price: 2500, stock: 4, cooperative_id: @cooperative_b.id } },
      headers: tenant_headers(@token_a, @cooperative_a),
      as: :json

    assert_response :created
    assert_equal @cooperative_a.id, response.parsed_body["cooperative_id"]
  end

  test "cooperative A cannot read, update, or delete cooperative B product" do
    headers = tenant_headers(@token_a, @cooperative_a)
    get "/api/v1/products/#{@product_b.id}", headers: headers
    assert_response :not_found

    patch "/api/v1/products/#{@product_b.id}", params: { product: { name: "Hacked" } }, headers: headers, as: :json
    assert_response :not_found

    delete "/api/v1/products/#{@product_b.id}", headers: headers
    assert_response :not_found
    assert_equal "Produk B", TenantDatabaseContext.with(@cooperative_b.id) { @product_b.reload.name }
  end

  test "user cannot select a cooperative without an active membership" do
    get "/api/v1/products", headers: tenant_headers(@token_a, @cooperative_b)
    assert_response :forbidden
  end

  test "anonymous requests cannot access products" do
    get "/api/v1/products", headers: { "X-Cooperative-Id" => @cooperative_a.id.to_s }
    assert_response :unauthorized
  end

  test "cashier cannot create or change catalog products" do
    cashier = User.create!(email: "cashier@example.com", full_name: "Cashier", password: "a-secure-password", password_confirmation: "a-secure-password")
    Membership.create!(user: cashier, cooperative: @cooperative_a, role: "cashier")
    token = issue_token(cashier)
    headers = tenant_headers(token, @cooperative_a)

    post "/api/v1/products", params: { product: { name: "Nope", sku: "NO-001", price: 10, stock: 1 } }, headers: headers, as: :json
    assert_response :forbidden
  end

  test "every fixed role can read catalog while catalog writes stay restricted" do
    Membership::ROLES.each_with_index do |role, index|
      user = User.create!(email: "#{role}@example.com", full_name: role.capitalize, password: "a-secure-password", password_confirmation: "a-secure-password")
      Membership.create!(user: user, cooperative: @cooperative_a, role: role)
      token = issue_token(user)
      headers = tenant_headers(token, @cooperative_a)

      get "/api/v1/products", headers: headers
      assert_response :success, "#{role} should read the catalog"

      post "/api/v1/products",
        params: { product: { name: "Produk #{role}", sku: "ROLE-#{index}", price: 10, stock: 1 } },
        headers: headers,
        as: :json
      if %w[owner admin manager].include?(role)
        assert_response :created, "#{role} should manage the catalog"
      else
        assert_response :forbidden, "#{role} should not manage the catalog"
      end
    end
  end

  test "staff cannot view the dashboard because it includes inventory valuation" do
    staff = User.create!(email: "staff@example.com", full_name: "Staff", password: "a-secure-password", password_confirmation: "a-secure-password")
    Membership.create!(user: staff, cooperative: @cooperative_a, role: "staff")

    get "/api/v1/dashboard", headers: tenant_headers(issue_token(staff), @cooperative_a)

    assert_response :forbidden
  end

  test "database row security hides tenant rows without context and scopes context to a transaction" do
    assert_equal 0, Product.where(id: @product_b.id).count

    TenantDatabaseContext.with(@cooperative_a.id) do
      assert_equal 0, Product.count
    end
    TenantDatabaseContext.with(@cooperative_b.id) do
      assert_equal [@product_b.id], Product.pluck(:id)
    end

    assert_equal 0, Product.where(id: @product_b.id).count
  end

  private

  def issue_token(user)
    raw = SecureRandom.urlsafe_base64(48)
    user.api_sessions.create!(token_digest: Digest::SHA256.hexdigest(raw), expires_at: 1.hour.from_now)
    raw
  end

  def tenant_headers(token, cooperative)
    { "Authorization" => "Bearer #{token}", "X-Cooperative-Id" => cooperative.id.to_s }
  end
end
