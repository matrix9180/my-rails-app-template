require "test_helper"

class Admin::Users::EventsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @admin_user = create(:user, role: :admin)
    @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
    sign_in_as @admin_user
  end

  test "should get index" do
    get admin_user_events_url(@target_user.username)
    assert_response :success
  end

  test "should display user's events" do
    event1 = @target_user.events.create!(action: "signed_in")
    event2 = @target_user.events.create!(action: "signed_out")

    get admin_user_events_url(@target_user.username)
    assert_match event1.action, response.body
    assert_match event2.action, response.body
  end

  test "should order events by created_at desc" do
    old_event = @target_user.events.create!(action: "signed_in", created_at: 2.days.ago)
    new_event = @target_user.events.create!(action: "signed_out", created_at: 1.day.ago)

    get admin_user_events_url(@target_user.username)
    assert_response :success
    # Check that newer event appears first in the response
    assert response.body.index(new_event.action) < response.body.index(old_event.action)
  end

  test "should paginate events" do
    30.times { @target_user.events.create!(action: "test_action") }
    get admin_user_events_url(@target_user.username)
    assert_response :success
  end

  test "should display event details" do
    Current.user_agent = "Test User Agent"
    Current.ip_address = "192.168.1.1"
    event = @target_user.events.create!(action: "signed_in")

    get admin_user_events_url(@target_user.username)
    assert_match event.action, response.body
    assert_match event.user_agent, response.body if event.user_agent.present?
    assert_match event.ip_address, response.body if event.ip_address.present?
  end

  test "should show message when user has no events" do
    get admin_user_events_url(@target_user.username)
    assert_match "no events", response.body
  end

  test "should find user by username (case insensitive)" do
    get admin_user_events_url(@target_user.username.upcase)
    assert_response :success
  end

  class AuthorizationTest < ActionDispatch::IntegrationTest
    def setup
      @admin_user = create(:user, role: :admin)
      @regular_user = create(:user, role: :user)
      @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
      sign_in_as @regular_user
    end

    test "should not allow access to events index" do
      get admin_user_events_url(@target_user.username)
      assert_redirected_to root_url
    end
  end

  class NotSignedInTest < ActionDispatch::IntegrationTest
    def setup
      @target_user = create(:user, role: :user, username: "targetuser", email: "target@example.com")
    end

    test "should redirect to sign in" do
      get admin_user_events_url(@target_user.username)
      assert_redirected_to sign_in_url
    end
  end
end
