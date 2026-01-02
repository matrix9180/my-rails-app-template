require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
  end

  test "should get new" do
    get sign_in_url
    assert_response :success
  end

  test "should sign in" do
    post sign_in_url, params: { email: @user.email, password: @user.password }
    assert_redirected_to root_url

    get root_url
    assert_response :success
  end

  test "should redirect to 2FA challenge when user has 2FA enabled" do
    @user.update!(otp_required_for_sign_in: true)

    post sign_in_url, params: { email: @user.email, password: @user.password }
    assert_redirected_to new_two_factor_authentication_challenge_totp_path
  end

  test "should not sign in with wrong credentials" do
    post sign_in_url, params: { email: @user.email, password: "WrongPassword123!@#" }
    assert_redirected_to sign_in_url(email_hint: @user.email)
    assert_equal "That email or password is incorrect", flash[:alert]

    get root_url
    assert_redirected_to sign_in_url
  end
end
