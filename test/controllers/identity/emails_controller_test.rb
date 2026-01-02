require "test_helper"

class Identity::EmailsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    sign_in_as @user
  end

  test "should get edit" do
    get edit_identity_email_url
    assert_response :success
  end

  test "should update email" do
    new_email = "new_email@example.com"
    patch identity_email_url, params: { email: new_email, password_challenge: @user.password }
    assert_redirected_to root_url
  end

  test "should not update email with wrong password challenge" do
    new_email = "new_email@example.com"
    patch identity_email_url, params: { email: new_email, password_challenge: "WrongPassword123!@#" }

    assert_response :unprocessable_content
    assert_match(/Password challenge is invalid/, response.body)
  end
end
