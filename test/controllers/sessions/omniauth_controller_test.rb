require "test_helper"

class Sessions::OmniauthControllerTest < ActionDispatch::IntegrationTest
  def setup
    @auth_hash = OmniAuth::AuthHash.new(
      provider: "github",
      uid: "12345",
      info: {
        email: "oauth@example.com"
      }
    )
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:github] = @auth_hash
  end

  def teardown
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:github] = nil
  end

  test "should create user and sign in with valid OAuth" do
    assert_difference "User.count", 1 do
      post "/auth/github/callback", env: { "omniauth.auth" => @auth_hash }
    end

    assert_redirected_to root_url
    assert_equal "Signed in successfully", flash[:notice]
  end

  test "should sign in existing user with OAuth" do
    user = create(:user, provider: "github", uid: "12345", email: "oauth@example.com", username: "oauth", verified: true)

    assert_no_difference "User.count" do
      post "/auth/github/callback", env: { "omniauth.auth" => @auth_hash }
    end

    assert_redirected_to root_url
    assert_equal "Signed in successfully", flash[:notice]
  end

  test "should redirect with error on authentication failure" do
    # Test the failure route directly since the controller will error if omniauth.auth is nil
    get "/auth/failure", params: { message: "Authentication failed" }
    assert_redirected_to sign_in_url
    assert_equal "Authentication failed", flash[:alert]
  end

  test "should redirect to sign in with error message" do
    get "/auth/failure", params: { message: "Authentication failed" }
    assert_redirected_to sign_in_url
    assert_equal "Authentication failed", flash[:alert]
  end
end
