require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    sign_in_as @user
  end

  test "should get index" do
    get root_url
    assert_response :success
  end
end
