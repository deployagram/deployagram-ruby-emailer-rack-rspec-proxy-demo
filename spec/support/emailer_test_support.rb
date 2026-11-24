require "net/http"
require "uri"
require_relative "../../lib/emailer/server"

# Shared by the service tests: the Emailer's path, its port, the helper that starts and stops it, and a helper
# that sends a request to it.
module EmailerTestSupport
  EMAILER_EMAIL_PATH = "/Emailer/email".freeze

  class << self
    def start_emailer
      @emailer = Emailer::Server.new.start
    end

    def stop_emailer
      @emailer&.stop
      @emailer = nil
    end
  end

  # Sends a request straight to the Emailer, and returns the response.
  def send_request(method, body: nil, content_type: "application/json", path: EMAILER_EMAIL_PATH)
    uri = URI("http://localhost:#{Emailer::Server::APP_PORT}#{path}")
    request = Net::HTTP.const_get(method.to_s.capitalize).new(uri)
    request["Accept"] = "application/json"
    if body
      request["Content-Type"] = content_type
      request.body = body
    end
    Net::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
  end
end
