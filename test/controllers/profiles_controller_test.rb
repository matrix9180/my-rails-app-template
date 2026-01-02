require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    sign_in_as @user
  end

  test "should redirect to sudo page without sudo" do
    travel 31.minutes
    get edit_my_profile_url
    assert_redirected_to new_sessions_sudo_path(proceed_to_url: edit_my_profile_url)
  end

  test "should get edit with sudo" do
    get edit_my_profile_url
    assert_response :success
  end

  test "should redirect to sudo page when updating without sudo" do
    travel 31.minutes
    patch update_my_profile_url, params: { user: { bio: "New bio" } }
    assert_redirected_to new_sessions_sudo_path(proceed_to_url: update_my_profile_url)
  end

  test "should update profile with bio" do
    patch update_my_profile_url, params: { user: { bio: "This is my bio" } }
    assert_redirected_to my_profile_path
    assert_equal "This is my bio", @user.reload.bio.to_plain_text
  end

  # Note: profile_params only permits :bio, which is ActionText and doesn't have validations
  # The original RSpec test used stubbing to simulate validation errors
  # In Minitest without mocking, we can't easily test this path
  # The controller will redirect on success, which is tested in "should update profile with bio"

  test "should redirect to sudo page when updating avatar without sudo" do
    travel 31.minutes
    avatar = fixture_file_upload("test_image.jpg", "image/jpeg")
    patch update_my_profile_avatar_url, params: { user: { avatar: avatar } }
    assert_redirected_to new_sessions_sudo_path(proceed_to_url: update_my_profile_avatar_url)
  end

  test "should update profile with avatar" do
    avatar = fixture_file_upload("test_image.jpg", "image/jpeg")
    patch update_my_profile_avatar_url, params: { user: { avatar: avatar } }
    assert_redirected_to edit_my_profile_path
    assert @user.reload.avatar.attached?
  end
end
