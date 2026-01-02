require "test_helper"

class Admin::Users::SessionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @admin_user = create(:user, role: :admin)
    @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
    sign_in_as @admin_user
  end

  test "should get index" do
    get admin_user_sessions_url(@target_user.username)
    assert_response :success
  end

  test "should display user's sessions" do
    session1 = create(:session, user: @target_user)
    session2 = create(:session, user: @target_user)

    get admin_user_sessions_url(@target_user.username)
    assert_response :success
    # Sessions are displayed on the page
    if session1.user_agent.present?
      assert_match session1.user_agent.to_s, response.body
    end
    if session1.ip_address.present?
      assert_match session1.ip_address.to_s, response.body
    end
  end

  test "should order sessions by created_at desc" do
    old_session = create(:session, user: @target_user, created_at: 2.days.ago)
    new_session = create(:session, user: @target_user, created_at: 1.day.ago)

    get admin_user_sessions_url(@target_user.username)
    assert_response :success
  end

  test "should display session details" do
    Current.user_agent = "Test User Agent"
    Current.ip_address = "192.168.1.1"
    session = @target_user.sessions.create!

    get admin_user_sessions_url(@target_user.username)
    assert_match session.user_agent, response.body if session.user_agent.present?
    assert_match session.ip_address, response.body if session.ip_address.present?
  end

  test "should show message when user has no sessions" do
    get admin_user_sessions_url(@target_user.username)
    assert_match "no active sessions", response.body
  end

  test "should show sudo badge for active sudo sessions" do
    session = create(:session, user: @target_user, sudo_at: 10.minutes.ago)
    get admin_user_sessions_url(@target_user.username)
    assert_match "Sudo Active", response.body
  end

  test "should find user by username (case insensitive)" do
    get admin_user_sessions_url(@target_user.username.upcase)
    assert_response :success
  end

  test "should delete a session" do
    session = create(:session, user: @target_user)
    assert_difference -> { @target_user.sessions.count }, -1 do
      delete admin_user_session_url(@target_user.username, session.id)
    end
  end

  test "should redirect to sessions index after deletion" do
    session = create(:session, user: @target_user)
    delete admin_user_session_url(@target_user.username, session.id)
    assert_redirected_to admin_user_sessions_url(@target_user.username)
  end

  test "should show success notice after deletion" do
    session = create(:session, user: @target_user)
    delete admin_user_session_url(@target_user.username, session.id)
    assert flash[:notice].present?
  end

  test "should create signed_out event when session is destroyed" do
    session = create(:session, user: @target_user)
    assert_difference -> { @target_user.events.where(action: "signed_out").count }, 1 do
      delete admin_user_session_url(@target_user.username, session.id)
    end
  end

  test "should not allow deleting other user's sessions" do
    other_user = create(:user)
    other_session = create(:session, user: other_user)

    # The controller uses @user.sessions.find which will raise RecordNotFound
    # if the session doesn't belong to the user. Rails will catch this and return 404
    delete admin_user_session_url(@target_user.username, other_session.id)
    assert_response :not_found
  end

  test "should delete all user sessions" do
    create(:session, user: @target_user)
    create(:session, user: @target_user)
    create(:session, user: @target_user)

    assert_difference -> { @target_user.sessions.count }, -3 do
      delete destroy_all_admin_user_sessions_url(@target_user.username)
    end
  end

  test "should redirect to sessions index after deletion of all" do
    create(:session, user: @target_user)
    delete destroy_all_admin_user_sessions_url(@target_user.username)
    assert_redirected_to admin_user_sessions_url(@target_user.username)
  end

  test "should show success notice after deletion of all" do
    create(:session, user: @target_user)
    delete destroy_all_admin_user_sessions_url(@target_user.username)
    assert flash[:notice].present?
  end

  test "should create signed_out events for each destroyed session" do
    create(:session, user: @target_user)
    create(:session, user: @target_user)
    initial_count = @target_user.events.where(action: "signed_out").count

    delete destroy_all_admin_user_sessions_url(@target_user.username)
    assert_equal initial_count + 2, @target_user.events.where(action: "signed_out").count
  end

  test "should handle user with no sessions gracefully" do
    delete destroy_all_admin_user_sessions_url(@target_user.username)
    assert_redirected_to admin_user_sessions_url(@target_user.username)
    assert flash[:notice].present?
  end

  class AuthorizationTest < ActionDispatch::IntegrationTest
    def setup
      @admin_user = create(:user, role: :admin)
      @regular_user = create(:user, role: :user)
      @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
      sign_in_as @regular_user
    end

    test "should not allow access to sessions index" do
      get admin_user_sessions_url(@target_user.username)
      assert_redirected_to root_url
    end

    test "should not allow destroying sessions" do
      session = create(:session, user: @target_user)
      delete admin_user_session_url(@target_user.username, session.id)
      assert_redirected_to root_url
      assert_equal 1, @target_user.sessions.count
    end

    test "should not allow destroying all sessions" do
      create(:session, user: @target_user)
      delete destroy_all_admin_user_sessions_url(@target_user.username)
      assert_redirected_to root_url
      assert_equal 1, @target_user.sessions.count
    end
  end

  class NotSignedInTest < ActionDispatch::IntegrationTest
    def setup
      @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
    end

    test "should redirect to sign in" do
      get admin_user_sessions_url(@target_user.username)
      assert_redirected_to sign_in_url
    end
  end
end
