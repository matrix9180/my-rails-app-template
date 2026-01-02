require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get sign_up_url
    assert_response :success
  end

  test "should sign up" do
    password = SecureRandom.alphanumeric(20) + "!@#"
    email = "newuser@example.com"
    username = "newuser123"

    assert_difference "User.count", 1 do
      post sign_up_url, params: { email: email, username: username, password: password, password_confirmation: password }
    end

    assert_redirected_to root_url
  end
end
