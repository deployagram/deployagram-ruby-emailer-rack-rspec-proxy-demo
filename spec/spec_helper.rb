require "rspec"
require_relative "support/emailer_test_support"

RSpec.configure do |config|
  config.include EmailerTestSupport

  # The Emailer runs in this process, as the application under test.
  config.before(:suite) { EmailerTestSupport.start_emailer }
  config.after(:suite) { EmailerTestSupport.stop_emailer }
end
