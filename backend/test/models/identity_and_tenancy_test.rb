require "test_helper"

class IdentityAndTenancyTest < ActiveSupport::TestCase
  test "normalizes email and authenticates password" do
    user = User.create!(email: " OWNER@EXAMPLE.COM ", full_name: "Owner", password: "a-secure-password", password_confirmation: "a-secure-password")
    assert_equal "owner@example.com", user.email
    assert user.authenticate("a-secure-password")
    assert_not user.authenticate("wrong-password")
  end

  test "membership roles are constrained" do
    user = User.create!(email: "member@example.com", full_name: "Member", password: "a-secure-password", password_confirmation: "a-secure-password")
    cooperative = Cooperative.create!(name: "Koperasi Satu", slug: "koperasi-satu")
    membership = Membership.new(user: user, cooperative: cooperative, role: "superuser")
    assert_not membership.valid?
  end

  test "fixed role matrix grants only the defined permissions" do
    expected_permissions = {
      "owner" => %i[catalog_manage members_manage finance_read cooperative_admin],
      "admin" => %i[catalog_manage members_manage finance_read cooperative_admin],
      "manager" => %i[catalog_manage inventory_manage pos_operate],
      "cashier" => %i[catalog_read pos_operate],
      "warehouse" => %i[catalog_read inventory_manage],
      "auditor" => %i[catalog_read finance_read audit_read],
      "staff" => %i[catalog_read]
    }

    expected_permissions.each do |role, permissions|
      membership = Membership.new(role: role, status: "active")
      permissions.each { |permission| assert membership.has_permission?(permission), "#{role} should have #{permission}" }
      assert_not membership.has_permission?(:platform_admin)
    end

    suspended_membership = Membership.new(role: "owner", status: "suspended")
    assert_not suspended_membership.has_permission?(:catalog_read)
  end
end
