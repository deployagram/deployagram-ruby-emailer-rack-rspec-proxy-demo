require "puma"
require "puma/events"
require_relative "app"

module Emailer
  # Runs the Emailer in this process, on port 8080 on all interfaces, so a container on this
  # machine can reach it through host.docker.internal.
  class Server
    APP_PORT = 8080

    def initialize(port: APP_PORT)
      @port = port
      @server = nil
    end

    def start
      @server = Puma::Server.new(App.new, Puma::Events.new, { min_threads: 1, max_threads: 4 })
      @server.add_tcp_listener("0.0.0.0", @port)
      @server.run
      self
    end

    def stop
      @server&.stop(true)
      @server = nil
    end
  end
end
