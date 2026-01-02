# == Schema Information
#
# Table name: sessions
#
#  id         :integer          not null, primary key
#  ip_address :string
#  sudo_at    :datetime         not null
#  user_agent :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_sessions_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "test_helper"

class SessionTest < ActiveSupport::TestCase
  should belong_to(:user)

  test "sets user_agent from Current before_create" do
    Current.user_agent = "Test Agent"
    session = build(:session)
    session.save!
    assert_equal "Test Agent", session.user_agent
  end

  test "sets ip_address from Current before_create" do
    Current.ip_address = "127.0.0.1"
    session = build(:session)
    session.save!
    assert_equal "127.0.0.1", session.ip_address
  end

  test "sets sudo_at to current time before_create" do
    user = create(:user)
    session = user.sessions.build
    assert_nil session.sudo_at
    session.save!
    assert_in_delta Time.current.to_f, session.sudo_at.to_f, 1
  end

  test "creates signed_in event after_create" do
    user = create(:user)
    assert_difference -> { user.events.where(action: "signed_in").count }, 1 do
      user.sessions.create!
    end
  end

  test "creates signed_out event after_destroy" do
    user = create(:user)
    session = user.sessions.create!
    assert_difference -> { user.events.where(action: "signed_out").count }, 1 do
      session.destroy
    end
  end

  test "returns true when sudo_at is within 30 minutes" do
    session = create(:session, sudo_at: 15.minutes.ago)
    assert session.sudo?
  end

  test "returns false when sudo_at is more than 30 minutes ago" do
    user = create(:user)
    session = user.sessions.create!
    travel 31.minutes
    assert_not session.sudo?
  end
end
