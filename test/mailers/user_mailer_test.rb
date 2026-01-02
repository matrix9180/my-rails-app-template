require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  def setup
    @user = create(:user)
  end

  test "sends password reset email" do
    mail = UserMailer.with(user: @user).password_reset
    assert_equal "Reset your password", mail.subject
    assert_equal [@user.email], mail.to
  end

  test "sends email verification email" do
    mail = UserMailer.with(user: @user).email_verification
    assert_equal "Verify your email", mail.subject
    assert_equal [@user.email], mail.to
  end

  test "sends passwordless sign in email" do
    mail = UserMailer.with(user: @user).passwordless
    assert_equal "Your sign in link", mail.subject
    assert_equal [@user.email], mail.to
  end
end
