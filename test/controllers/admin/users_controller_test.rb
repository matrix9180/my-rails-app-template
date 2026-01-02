require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @admin_user = create(:user, role: :admin)
    @regular_user = create(:user, role: :user)
    @other_user = create(:user, role: :user, username: "otheruser", email: "other@example.com")
    sign_in_as @admin_user
  end

  test "should get index" do
    get admin_users_url
    assert_response :success
  end

  test "should list all users" do
    @regular_user
    @other_user
    get admin_users_url
    assert_match @regular_user.username, response.body
    assert_match @other_user.username, response.body
  end

  test "should order users by created_at desc" do
    old_user = create(:user, created_at: 2.days.ago)
    new_user = create(:user, created_at: 1.day.ago)
    get admin_users_url
    assert_match(/#{new_user.username}.*#{old_user.username}/m, response.body)
  end

  test "should filter users by username" do
    create(:user, username: "john_doe", email: "john@example.com")
    create(:user, username: "jane_smith", email: "jane@example.com")
    get admin_users_url, params: { search: "john" }
    assert_match "john_doe", response.body
    assert_no_match "jane_smith", response.body
  end

  test "should filter users by email" do
    create(:user, username: "user1", email: "john@example.com")
    create(:user, username: "user2", email: "jane@example.com")
    get admin_users_url, params: { search: "john@example.com" }
    assert_match "user1", response.body
    assert_no_match "user2", response.body
  end

  test "should be case insensitive" do
    user = create(:user, username: "JohnDoe", email: "john@example.com")
    get admin_users_url, params: { search: "johndoe" }
    # Username is normalized to lowercase in the database
    assert_match user.username.downcase, response.body
  end

  test "should filter users by role" do
    admin1 = create(:user, role: :admin)
    regular1 = create(:user, role: :user)
    get admin_users_url, params: { role: "admin" }
    assert_match admin1.username, response.body
    assert_no_match regular1.username, response.body
  end

  test "should paginate users" do
    30.times { create(:user) }
    get admin_users_url
    assert_response :success
  end

  test "should get show" do
    get admin_user_url(@other_user.username)
    assert_response :success
  end

  test "should display user information" do
    get admin_user_url(@other_user.username)
    assert_match @other_user.username, response.body
    assert_match @other_user.email, response.body
  end

  test "should display user statistics" do
    get admin_user_url(@other_user.username)
    assert_match "Active Sessions", response.body
    assert_match "Total Events", response.body
  end

  test "should find user by username (case insensitive)" do
    get admin_user_url(@other_user.username.upcase)
    assert_response :success
  end

  test "should get edit" do
    get edit_admin_user_url(@other_user.username)
    assert_response :success
  end

  test "should display edit form" do
    get edit_admin_user_url(@other_user.username)
    assert_match @other_user.username, response.body
    assert_match @other_user.email, response.body
  end

  test "should update user email" do
    patch admin_user_url(@other_user.username), params: { user: { email: "newemail@example.com" } }
    assert_redirected_to admin_user_url(@other_user.reload.username)
    assert_equal "newemail@example.com", @other_user.reload.email
  end

  test "should update user username" do
    patch admin_user_url(@other_user.username), params: { user: { username: "newname" } }
    assert_redirected_to admin_user_url("newname")
    assert_equal "newname", @other_user.reload.username
  end

  test "should update user role" do
    patch admin_user_url(@other_user.username), params: { user: { role: "admin" } }
    assert_redirected_to admin_user_url(@other_user.username)
    assert_equal "admin", @other_user.reload.role
  end

  test "should not allow admin to change their own role" do
    original_role = @admin_user.role
    patch admin_user_url(@admin_user.username), params: { user: { role: "user" } }
    assert_redirected_to admin_user_url(@admin_user.username)
    assert_equal original_role, @admin_user.reload.role
  end

  test "should update verified status" do
    @other_user.update!(verified: false)
    patch admin_user_url(@other_user.username), params: { user: { verified: true } }
    assert_redirected_to admin_user_url(@other_user.username)
    assert_equal true, @other_user.reload.verified
  end

  test "should show success notice" do
    patch admin_user_url(@other_user.username), params: { user: { email: "newemail@example.com" } }
    assert flash[:notice].present?
  end

  test "should render edit on validation error" do
    # Test with invalid email format to trigger validation error
    patch admin_user_url(@other_user.username), params: { user: { email: "invalid-email" } }
    assert_response :unprocessable_content
  end

  test "should delete user" do
    user_to_delete = create(:user)
    assert_difference "User.count", -1 do
      delete admin_user_url(user_to_delete.username)
    end
  end

  test "should redirect to users index after deletion" do
    user_to_delete = create(:user)
    delete admin_user_url(user_to_delete.username)
    assert_redirected_to admin_users_url
  end

  test "should show success notice after deletion" do
    user_to_delete = create(:user)
    delete admin_user_url(user_to_delete.username)
    assert flash[:notice].present?
  end

  test "should not allow admin to delete themselves" do
    assert_no_difference "User.count" do
      delete admin_user_url(@admin_user.username)
    end
  end

  test "should show alert when trying to delete self" do
    delete admin_user_url(@admin_user.username)
    assert_redirected_to admin_users_url
    assert flash[:alert].present?
  end

  class AuthorizationTest < ActionDispatch::IntegrationTest
    def setup
      @admin_user = create(:user, role: :admin)
      @regular_user = create(:user, role: :user)
      @other_user = create(:user, role: :user, username: "otheruser", email: "other@example.com")
      sign_in_as @regular_user
    end

    test "should not allow access to index" do
      get admin_users_url
      assert_redirected_to root_url
    end

    test "should not allow access to show" do
      get admin_user_url(@other_user.username)
      assert_redirected_to root_url
    end

    test "should not allow access to edit" do
      get edit_admin_user_url(@other_user.username)
      assert_redirected_to root_url
    end

    test "should not allow update" do
      patch admin_user_url(@other_user.username), params: { user: { email: "hacked@example.com" } }
      assert_redirected_to root_url
      assert_not_equal "hacked@example.com", @other_user.reload.email
    end

    test "should not allow destroy" do
      # Ensure other_user is created before checking count
      @other_user
      initial_count = User.count
      delete admin_user_url(@other_user.username)
      assert_equal initial_count, User.count
      assert_redirected_to root_url
    end
  end
end
