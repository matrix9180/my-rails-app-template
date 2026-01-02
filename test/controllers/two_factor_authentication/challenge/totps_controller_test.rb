require "test_helper"

class TwoFactorAuthentication::Challenge::TotpsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, otp_required_for_sign_in: true)
  end

  test "should get new" do
    challenge_token = @user.signed_id(purpose: :authentication_challenge, expires_in: 20.minutes)
    post sign_in_url, params: { email: @user.email, password: @user.password }
    # Session is set by the sign-in process

    get new_two_factor_authentication_challenge_totp_url
    assert_response :success
  end

  test "should redirect if challenge token is invalid" do
    get new_two_factor_authentication_challenge_totp_url
    assert_redirected_to sign_in_url
    assert_equal "That's taking too long. Please re-enter your password and try again", flash[:alert]
  end

  test "should sign in with valid TOTP code" do
    totp = ROTP::TOTP.new(@user.otp_secret, issuer: "YourAppName")
    # Simulate the sign-in process that sets the challenge token
    post sign_in_url, params: { email: @user.email, password: @user.password }

    code = totp.now

    post two_factor_authentication_challenge_totp_url, params: { code: code }
    assert_redirected_to root_url
    assert_equal "Signed in successfully", flash[:notice]
  end

  test "should not sign in with invalid TOTP code" do
    post sign_in_url, params: { email: @user.email, password: @user.password }

    post two_factor_authentication_challenge_totp_url, params: { code: "000000" }
    assert_redirected_to new_two_factor_authentication_challenge_totp_url
    assert_equal "That code didn't work. Please try again", flash[:alert]
  end
end
