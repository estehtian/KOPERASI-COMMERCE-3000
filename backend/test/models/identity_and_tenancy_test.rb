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
end
