require "dotenv"
require "deployagram/rspec"
require_relative "support/emailer_test_support"

Dotenv.load(File.expand_path("../.env", __dir__))

RSpec.configure do |config|
  config.include EmailerTestSupport

  # The Emailer runs in this process, as the application under test.
  config.before(:suite) { EmailerTestSupport.start_emailer }
  config.after(:suite) { EmailerTestSupport.stop_emailer }

  # Deployagram: finds or starts the Collector and Proxy once, posts the Proxy configuration before
  # each example, and ends each example's sequence diagram. It must run after the hooks above.
  Deployagram::RSpec.install(config, proxy_config: EmailerTestSupport::PROXY_CONFIG)
end
