require "test_helper"

class Sessions::SudosControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    sign_in_as @user
  end

  test "should get new" do
    get new_sessions_sudo_url
    assert_response :success
  end

  test "should authenticate with correct password" do
    proceed_to_url = root_url
    post sessions_sudo_url, params: { password: @user.password, proceed_to_url: proceed_to_url }
    assert_redirected_to proceed_to_url
  end

  test "should not authenticate with incorrect password" do
    proceed_to_url = root_url
    post sessions_sudo_url, params: { password: "WrongPassword123!@#", proceed_to_url: proceed_to_url }
    assert_redirected_to new_sessions_sudo_path(proceed_to_url: proceed_to_url)
    assert_equal "The password you entered is incorrect", flash[:alert]
  end

  test "updates sudo_at timestamp" do
    session = @user.sessions.last
    old_sudo_at = session.sudo_at
    travel 1.hour

    post sessions_sudo_url, params: { password: @user.password, proceed_to_url: root_url }
    session.reload
    assert session.sudo_at > old_sudo_at
  end
end
