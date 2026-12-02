require "net/http"
require "uri"
require_relative "../../lib/emailer/server"

# Shared by the service tests: the Emailer's ports and paths, the Proxy configuration that routes
# DontForget -> Emailer through the Proxy, and helpers that send requests through the Proxy.
module EmailerTestSupport
  EMAILER_EMAIL_PATH = "/Emailer/email".freeze
  APP_URL_FOR_PROXY = "http://host.docker.internal:#{Emailer::Server::APP_PORT}".freeze

  # Posted to the Proxy before each example. The caller is namespaced to DontForget, as AGENTS.md asks for Emailer tests.
  # The Node Emailer demos use EmailClient, so their diagrams show that name.
  PROXY_CONFIG = {
    "proxy.namesOfSourceApps.Emailer/email" => "ORG_ctm_01m33xaqvq0975h46w6bb18098:DontForget",
    "proxy.proxiedAppNames.Emailer/email" => "Emailer",
    "proxy.proxiedApps.Emailer/email" => "#{APP_URL_FOR_PROXY}#{EMAILER_EMAIL_PATH}",
  }.freeze

  class << self
    def start_emailer
      @emailer = Emailer::Server.new.start
    end

    def stop_emailer
      @emailer&.stop
      @emailer = nil
    end
  end

  # The Proxy's base URL, from the Deployagram environment that spec_helper.rb started.
  def proxy_url
    Deployagram::RSpec.suite.environment.proxy.url
  end

  # Sends a request through the Proxy, which forwards it to the Emailer and records the exchange.
  def send_through_proxy(method, body: nil, content_type: "application/json", path: EMAILER_EMAIL_PATH)
    uri = URI(proxy_url + path)
    request = Net::HTTP.const_get(method.to_s.capitalize).new(uri)
    request["Accept"] = "application/json"
    if body
      request["Content-Type"] = content_type
      request.body = body
    end
    Net::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
  end
end
