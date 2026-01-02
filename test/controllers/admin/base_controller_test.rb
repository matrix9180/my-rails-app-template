require "test_helper"

class Admin::BaseControllerTest < ActionDispatch::IntegrationTest
  def setup
    @admin_user = create(:user, role: :admin)
    @regular_user = create(:user, role: :user)
  end

  test "should redirect to sign in page when user is not signed in" do
    get admin_users_url
    assert_redirected_to sign_in_url
  end

  test "should redirect to root with alert when user is not an admin" do
    sign_in_as @regular_user
    get admin_users_url
    assert_redirected_to root_url
    assert flash[:alert].present?
  end

  test "should allow access to admin pages when user is an admin" do
    sign_in_as @admin_user
    get admin_users_url
    assert_response :success
  end
end
