require "test_helper"

class Admin::Users::AvatarsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @admin_user = create(:user, role: :admin)
    @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
    sign_in_as @admin_user
  end

  test "should get show when user has an avatar" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    get admin_user_avatar_url(@target_user.username)
    assert_response :success
  end

  test "should display avatar image" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    get admin_user_avatar_url(@target_user.username)
    assert_match "test_image.jpg", response.body
  end

  test "should display avatar details" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    get admin_user_avatar_url(@target_user.username)
    assert_match "Avatar Details", response.body
    assert_match @target_user.avatar.filename.to_s, response.body
    assert_match @target_user.avatar.content_type, response.body
  end

  test "should display file size" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    get admin_user_avatar_url(@target_user.username)
    assert_match "File Size", response.body
  end

  test "should display uploaded date" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    get admin_user_avatar_url(@target_user.username)
    assert_match "Uploaded At", response.body
  end

  test "should find user by username (case insensitive)" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    get admin_user_avatar_url(@target_user.username.upcase)
    assert_response :success
  end

  test "should show message when user has no avatar" do
    get admin_user_avatar_url(@target_user.username)
    assert_match "no avatar", response.body
  end

  test "should delete the avatar" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    assert @target_user.avatar.attached?
    delete admin_user_avatar_url(@target_user.username)
    assert_not @target_user.reload.avatar.attached?
  end

  test "should redirect to user show page after deletion" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    delete admin_user_avatar_url(@target_user.username)
    assert_redirected_to admin_user_url(@target_user.username)
  end

  test "should show success notice after deletion" do
    @target_user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
      filename: "test_image.jpg",
      content_type: "image/jpeg"
    )

    delete admin_user_avatar_url(@target_user.username)
    assert flash[:notice].present?
  end

  test "should handle deletion gracefully when user has no avatar" do
    assert_not @target_user.avatar.attached?
    delete admin_user_avatar_url(@target_user.username)
    assert_redirected_to admin_user_url(@target_user.username)
    assert flash[:notice].present?
  end

  class AuthorizationTest < ActionDispatch::IntegrationTest
    def setup
      @admin_user = create(:user, role: :admin)
      @regular_user = create(:user, role: :user)
      @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
      sign_in_as @regular_user
    end

    test "should not allow access to avatar show" do
      get admin_user_avatar_url(@target_user.username)
      assert_redirected_to root_url
    end

    test "should not allow destroying avatar" do
      @target_user.avatar.attach(
        io: File.open(Rails.root.join("test/fixtures/files/test_image.jpg")),
        filename: "test_image.jpg",
        content_type: "image/jpeg"
      )
      delete admin_user_avatar_url(@target_user.username)
      assert_redirected_to root_url
      assert @target_user.reload.avatar.attached?
    end
  end

  class NotSignedInTest < ActionDispatch::IntegrationTest
    def setup
      @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
    end

    test "should redirect to sign in" do
      get admin_user_avatar_url(@target_user.username)
      assert_redirected_to sign_in_url
    end
  end
end
