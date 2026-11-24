require_relative "email"

module Emailer
  # The Emailer as a plain Rack application. It serves POST /Emailer/email:
  # 204 for a valid email, 400 for a malformed body, 405 for any method other than POST,
  # and 404 for any other path. It logs each valid email and does not send anything.
  class App
    EMAIL_PATH = "/Emailer/email".freeze
    JSON_HEADERS = { "content-type" => "application/json" }.freeze

    def call(env)
      return [404, {}, []] unless env["PATH_INFO"] == EMAIL_PATH
      return [405, JSON_HEADERS, []] unless env["REQUEST_METHOD"] == "POST"

      email = EmailParser.parse(env["rack.input"].read)
      log_receipt(email)
      [204, JSON_HEADERS, []]
    rescue MalformedEmailError => e
      warn "Rejected malformed email request: #{e.message}"
      [400, JSON_HEADERS, []]
    end

    private

    def log_receipt(email)
      # Missing fields are logged as "null", as the Java and Node Emailers do.
      puts %(Received email for #{show(email.email)} with subject "#{show(email.subject)}": #{show(email.body)})
    end

    def show(value)
      value.nil? ? "null" : value
    end
  end
end
