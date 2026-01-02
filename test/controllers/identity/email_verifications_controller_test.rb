require "test_helper"

class Identity::EmailVerificationsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = sign_in_as(create(:user))
    @user.update! verified: false
  end

  test "should send a verification email" do
    assert_difference -> { ActionMailer::Base.deliveries.count }, 1 do
      perform_enqueued_jobs do
        post identity_email_verification_url
      end
    end

    assert_redirected_to root_url
    assert_equal "Verify your email", ActionMailer::Base.deliveries.last.subject
    assert_equal [@user.email], ActionMailer::Base.deliveries.last.to
  end

  test "should verify email" do
    sid = @user.generate_token_for(:email_verification)

    get identity_email_verification_url(sid: sid, email: @user.email)
    assert_redirected_to root_url
  end

  test "should not verify email with expired token" do
    sid = @user.generate_token_for(:email_verification)

    travel 3.days

    get identity_email_verification_url(sid: sid, email: @user.email)

    assert_redirected_to edit_identity_email_url
    assert_equal "That email verification link is invalid", flash[:alert]
  end
end
