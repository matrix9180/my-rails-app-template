# == Schema Information
#
# Table name: users
#
#  id                       :integer          not null, primary key
#  email                    :string          not null
#  otp_required_for_sign_in :boolean         default(FALSE), not null
#  otp_secret               :string          not null
#  password_digest          :string          not null
#  provider                 :string
#  role                     :integer         default(0), not null
#  theme                    :integer         default("light"), not null
#  uid                      :string
#  username                 :string
#  verified                 :boolean         default(FALSE), not null
#  created_at               :datetime        not null
#  updated_at               :datetime        not null
#
# Indexes
#
#  index_users_on_email     (email) UNIQUE
#  index_users_on_username  (username) UNIQUE
#
require "test_helper"

class UserTest < ActiveSupport::TestCase
  def subject
    @subject ||= build(:user)
  end

  should have_many(:sessions).dependent(:destroy)
  should have_many(:recovery_codes).dependent(:destroy)
  should have_many(:sign_in_tokens).dependent(:destroy)
  should have_many(:events).dependent(:destroy)

  should define_enum_for(:role).with_values(user: 0, admin: 1_000)

  should validate_presence_of(:email)
  should allow_value("user@example.com").for(:email)
  should_not allow_value("invalid").for(:email)
  should_not allow_value("invalid@").for(:email)

  should validate_presence_of(:username)
  should allow_value("username123").for(:username)
  should allow_value("User123").for(:username)
  should allow_value("user_name").for(:username)
  should allow_value("user-name").for(:username)

  # Password length validation is tested implicitly through user creation in factories
  # The not_pwned validator makes it difficult to test password length directly
  # without mocking, so we rely on integration tests to verify password requirements

  test "rejects usernames with spaces" do
    user = build(:user, username: "user name")
    assert_not user.valid?
    assert user.errors[:username].present?
  end

  test "rejects usernames with special characters" do
    invalid_usernames = [
      "user!name",
      "user@name",
      "user#name",
      "user$name",
      "user%name",
      "user^name",
      "user&name",
      "user*name",
      "user(name",
      "user)name",
      "user+name",
      "user=name",
      "user[name",
      "user]name",
      "user{name",
      "user}name",
      "user|name",
      "user\\name",
      "user:name",
      "user;name",
      "user\"name",
      "user'name",
      "user<name",
      "user>name",
      "user,name",
      "user.name",
      "user/name",
      "user?name",
      "user~name",
      "user`name"
    ]

    invalid_usernames.each do |username|
      user = build(:user, username: username)
      assert_not user.valid?, "Expected '#{username}' to be invalid"
      assert user.errors[:username].present?, "Expected '#{username}' to have username error"
    end
  end

  test "rejects usernames with emojis" do
    invalid_usernames = [
      "user😀name",
      "user🎉name",
      "user❤️name",
      "user👍name",
      "😀username",
      "username😀"
    ]

    invalid_usernames.each do |username|
      user = build(:user, username: username)
      assert_not user.valid?, "Expected '#{username}' to be invalid"
      assert user.errors[:username].present?, "Expected '#{username}' to have username error"
    end
  end

  test "rejects usernames with unicode characters" do
    invalid_usernames = [
      "userñame",
      "useréname",
      "user中文name",
      "user日本語name",
      "userрусскийname"
    ]

    invalid_usernames.each do |username|
      user = build(:user, username: username)
      assert_not user.valid?, "Expected '#{username}' to be invalid"
      assert user.errors[:username].present?, "Expected '#{username}' to have username error"
    end
  end

  test "validates email uniqueness case insensitively" do
    create(:user, email: "test@example.com")
    user = build(:user, email: "TEST@EXAMPLE.COM")
    assert_not user.valid?
    assert user.errors[:email].present?
  end

  test "validates username uniqueness case insensitively" do
    create(:user, username: "testuser")
    user = build(:user, username: "TESTUSER")
    assert_not user.valid?
    assert user.errors[:username].present?
  end

  test "normalizes email to lowercase" do
    user = create(:user, email: "Test@Example.COM")
    assert_equal "test@example.com", user.email
  end

  test "strips whitespace from email" do
    user = create(:user, email: "  test@example.com  ")
    assert_equal "test@example.com", user.email
  end

  test "normalizes username to lowercase" do
    user = create(:user, username: "TestUser123")
    assert_equal "testuser123", user.username
  end

  test "strips whitespace from username" do
    user = create(:user, username: "  testuser  ")
    assert_equal "testuser", user.username
  end

  test "generates otp_secret before validation on create" do
    user = build(:user)
    assert_nil user.otp_secret
    user.valid?
    assert user.otp_secret.present?
  end

  test "sets verified to false when email changes" do
    user = create(:user, verified: true)
    user.update!(email: "newemail@example.com")
    assert_equal false, user.verified
  end

  test "does not change verified when email does not change" do
    user = create(:user, verified: true)
    user.update!(verified: true)
    assert_equal true, user.verified
  end

  test "creates password_changed event when password changes" do
    user = create(:user)
    assert_difference -> { user.events.where(action: "password_changed").count }, 1 do
      user.update!(password: SecureRandom.alphanumeric(20) + "!@#")
    end
  end

  test "creates email_verification_requested event when email changes" do
    user = create(:user)
    assert_difference -> { user.events.where(action: "email_verification_requested").count }, 1 do
      user.update!(email: "newemail@example.com")
    end
  end

  test "creates email_verified event when verified changes to true" do
    user = create(:user, verified: false)
    assert_difference -> { user.events.where(action: "email_verified").count }, 1 do
      user.update!(verified: true)
    end
  end

  test "does not create email_verified event when verified changes to false" do
    user = create(:user, verified: true)
    assert_no_difference -> { user.events.where(action: "email_verified").count } do
      user.update!(verified: false)
    end
  end

  test "deletes other sessions when password changes" do
    user = create(:user)
    session1 = user.sessions.create!
    session2 = user.sessions.create!
    Current.session = session1

    user.update!(password: SecureRandom.alphanumeric(20) + "!@#")

    assert Session.find_by(id: session1.id).present?
    assert_nil Session.find_by(id: session2.id)
  end

  test "generates email_verification token" do
    user = create(:user)
    token = user.generate_token_for(:email_verification)
    assert token.present?
  end

  test "generates password_reset token" do
    user = create(:user)
    token = user.generate_token_for(:password_reset)
    assert token.present?
  end

  test "can find user by email_verification token" do
    user = create(:user)
    token = user.generate_token_for(:email_verification)
    found_user = User.find_by_token_for(:email_verification, token)
    assert_equal user, found_user
  end

  test "can find user by password_reset token" do
    user = create(:user)
    token = user.generate_token_for(:password_reset)
    found_user = User.find_by_token_for(:password_reset, token)
    assert_equal user, found_user
  end

  test "has secure password" do
    user = create(:user)
    assert user.password_digest.present?
    assert_not_equal user.password_digest, user.password
  end

  test "authenticates with correct password" do
    user = create(:user)
    assert user.authenticate(user.password)
  end

  test "does not authenticate with incorrect password" do
    user = create(:user)
    assert_equal false, user.authenticate("wrongpassword")
  end
end
