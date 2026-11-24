require "json"

module Emailer
  # The request body accepted by the Emailer. A missing or null field is kept as nil.
  # Mirrors the Node parseEmail and the Java Email record.
  Email = Struct.new(:email, :subject, :body, keyword_init: true)

  # Raised when a request body cannot be read as an Email.
  class MalformedEmailError < StandardError; end

  FIELDS = %w[email subject body].freeze

  module EmailParser
    module_function

    # Follows the Jackson behaviour of the Java original:
    # - the body must be valid JSON and a JSON object;
    # - unknown properties are rejected;
    # - missing fields become nil;
    # - strings and nil are accepted; numbers and booleans are coerced to strings;
    #   objects and arrays are rejected.
    def parse(raw_body)
      parsed = begin
        JSON.parse(raw_body)
      rescue JSON::ParserError => e
        raise MalformedEmailError, e.message
      end

      raise MalformedEmailError, "expected a JSON object" unless parsed.is_a?(Hash)

      unknown = parsed.keys - FIELDS
      raise MalformedEmailError, %(unrecognised property "#{unknown.first}") unless unknown.empty?

      Email.new(
        email: nullable_string(parsed["email"], "email"),
        subject: nullable_string(parsed["subject"], "subject"),
        body: nullable_string(parsed["body"], "body"),
      )
    end

    def nullable_string(value, field)
      case value
      when nil then nil
      when String then value
      when Numeric, TrueClass, FalseClass then value.to_s
      else raise MalformedEmailError, %(property "#{field}" must be a scalar value)
      end
    end
  end
end
