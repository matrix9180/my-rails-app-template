require "test_helper"

class TwoFactorAuthentication::Challenge::RecoveryCodesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, otp_required_for_sign_in: true)
  end

  test "should get new" do
    post sign_in_url, params: { email: @user.email, password: @user.password }
    # Session is set by the sign-in process

    get new_two_factor_authentication_challenge_recovery_codes_url
    assert_response :success
  end

  test "should redirect if challenge token is invalid" do
    get new_two_factor_authentication_challenge_recovery_codes_url
    assert_redirected_to sign_in_url
    assert_equal "That's taking too long. Please re-enter your password and try again", flash[:alert]
  end

  test "should sign in with valid recovery code" do
    recovery_code = create(:recovery_code, user: @user, used: false)
    # Simulate the sign-in process that sets the challenge token
    post sign_in_url, params: { email: @user.email, password: @user.password }

    post two_factor_authentication_challenge_recovery_codes_url, params: { code: recovery_code.code }
    assert_redirected_to root_url
    assert_equal "Signed in successfully", flash[:notice]
    assert_equal true, recovery_code.reload.used
  end

  test "should not sign in with invalid recovery code" do
    post sign_in_url, params: { email: @user.email, password: @user.password }

    post two_factor_authentication_challenge_recovery_codes_url, params: { code: "invalid_code" }
    assert_redirected_to new_two_factor_authentication_challenge_recovery_codes_url
    assert_equal "That code didn't work. Please try again", flash[:alert]
  end

  test "should not sign in with used recovery code" do
    recovery_code = create(:recovery_code, user: @user, used: false)
    recovery_code.update!(used: true)
    post sign_in_url, params: { email: @user.email, password: @user.password }

    post two_factor_authentication_challenge_recovery_codes_url, params: { code: recovery_code.code }
    assert_redirected_to new_two_factor_authentication_challenge_recovery_codes_url
    assert_equal "That code didn't work. Please try again", flash[:alert]
  end
end
