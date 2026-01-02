# == Schema Information
#
# Table name: events
#
#  id         :integer          not null, primary key
#  action     :string           not null
#  ip_address :string
#  user_agent :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_events_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "test_helper"

class EventTest < ActiveSupport::TestCase
  should belong_to(:user)

  test "sets user_agent from Current before_create" do
    Current.user_agent = "Test Agent"
    user = create(:user)
    event = user.events.build(action: "test_action")
    event.save!
    assert_equal "Test Agent", event.user_agent
  end

  test "sets ip_address from Current before_create" do
    Current.ip_address = "127.0.0.1"
    user = create(:user)
    event = user.events.build(action: "test_action")
    event.save!
    assert_equal "127.0.0.1", event.ip_address
  end
end
