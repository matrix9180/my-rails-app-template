module AuthenticationHelpers
  def sign_in_as(user)
    post(sign_in_url, params: { email: user.email, password: user.password })
    user
  end
end

# Include in ActionDispatch::IntegrationTest for controller/request tests
class ActionDispatch::IntegrationTest
  include AuthenticationHelpers
end
