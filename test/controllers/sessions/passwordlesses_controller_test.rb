require "test_helper"

class Sessions::PasswordlessesControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get new_sessions_passwordless_url
    assert_response :success
  end

  test "should sign in with valid token" do
    user = create(:user, verified: true)
    sign_in_token = user.sign_in_tokens.create!
    sid = sign_in_token.signed_id(expires_in: 1.day)

    get edit_sessions_passwordless_url(sid: sid)
    assert_redirected_to root_url
    assert_equal "Signed in successfully", flash[:notice]
  end

  test "should not sign in with invalid token" do
    get edit_sessions_passwordless_url(sid: "invalid_token")
    assert_redirected_to new_sessions_passwordless_url
    assert_equal "That sign in link is invalid", flash[:alert]
  end

  test "should not sign in with expired token" do
    user = create(:user, verified: true)
    sign_in_token = user.sign_in_tokens.create!
    sid = sign_in_token.signed_id(expires_in: 1.day)
    travel 2.days

    get edit_sessions_passwordless_url(sid: sid)
    assert_redirected_to new_sessions_passwordless_url
    assert_equal "That sign in link is invalid", flash[:alert]
  end

  test "revokes all sign in tokens after successful sign in" do
    user = create(:user, verified: true)
    token1 = user.sign_in_tokens.create!
    token2 = user.sign_in_tokens.create!
    sid = token1.signed_id(expires_in: 1.day)

    assert_difference -> { user.sign_in_tokens.count }, -2 do
      get edit_sessions_passwordless_url(sid: sid)
    end
  end

  test "should send passwordless email to verified user" do
    user = create(:user, verified: true)

    assert_difference -> { ActionMailer::Base.deliveries.count }, 1 do
      perform_enqueued_jobs do
        post sessions_passwordless_url, params: { email: user.email }
      end
    end

    assert_redirected_to sign_in_url
    assert_equal "Check your email for sign in instructions", flash[:notice]
    assert_equal "Your sign in link", ActionMailer::Base.deliveries.last.subject
    assert_equal [user.email], ActionMailer::Base.deliveries.last.to
  end

  test "should not send email to unverified user" do
    user = create(:user, verified: false)

    assert_no_difference -> { ActionMailer::Base.deliveries.count } do
      perform_enqueued_jobs do
        post sessions_passwordless_url, params: { email: user.email }
      end
    end

    assert_redirected_to new_sessions_passwordless_url
    assert_equal "You can't sign in until you verify your email", flash[:alert]
  end

  test "should not send email to nonexistent user" do
    assert_no_difference -> { ActionMailer::Base.deliveries.count } do
      perform_enqueued_jobs do
        post sessions_passwordless_url, params: { email: "nonexistent@example.com" }
      end
    end

    assert_redirected_to new_sessions_passwordless_url
    assert_equal "You can't sign in until you verify your email", flash[:alert]
  end
end
