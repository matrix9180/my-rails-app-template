ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Prevent database truncation if the environment is production
abort("The Rails environment is running in production mode!") if Rails.env.production?

# Require shoulda-context for should syntax
require "shoulda/context"

# Require shoulda-matchers
require "shoulda-matchers"

# Configure shoulda-matchers
Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :minitest
    with.library :rails
  end
end

# Extend ActiveSupport::TestCase with shoulda-context
class ActiveSupport::TestCase
  extend Shoulda::Context::DSL
end

# Require support files
Dir[Rails.root.join("test", "support", "**", "*.rb")].each { |f| require f }

# Include FactoryBot methods
include FactoryBot::Syntax::Methods

# Include ActiveSupport::Testing::TimeHelpers for time travel
include ActiveSupport::Testing::TimeHelpers
