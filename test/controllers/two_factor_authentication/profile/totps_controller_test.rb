require "test_helper"

class TwoFactorAuthentication::Profile::TotpsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    sign_in_as @user
  end

  test "should get new" do
    get new_two_factor_authentication_profile_totp_url
    assert_response :success
  end

  test "should enable 2FA with valid TOTP code" do
    totp = ROTP::TOTP.new(@user.otp_secret, issuer: "YourAppName")
    code = totp.now

    assert_changes -> { @user.reload.otp_required_for_sign_in }, from: false, to: true do
      post two_factor_authentication_profile_totp_url, params: { code: code }
    end

    assert_redirected_to settings_two_factor_authentication_recovery_codes_path
  end

  test "should not enable 2FA with invalid TOTP code" do
    post two_factor_authentication_profile_totp_url, params: { code: "000000" }
    assert_redirected_to new_two_factor_authentication_profile_totp_url
    assert_equal "That code didn't work. Please try again", flash[:alert]
    assert_equal false, @user.reload.otp_required_for_sign_in
  end

  test "should regenerate OTP secret" do
    old_secret = @user.otp_secret

    patch two_factor_authentication_profile_totp_url
    assert_redirected_to new_two_factor_authentication_profile_totp_url
    assert_not_equal old_secret, @user.reload.otp_secret
  end
end
