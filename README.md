# Deployagram Ruby Emailer demo (Rack, RSpec, HTTP Proxy)

The Ruby port of the Emailer in `DEMOS/nodejs/deployagram-nodejs-emailer-vitest-proxy-demo`. The application is a
plain Rack app served by Puma. The service tests run under RSpec and call the application through the Deployagram
HTTP Proxy, which records the traffic for the Collector.

The application accepts `POST /Emailer/email` and returns:

| Situation | Response |
|---|---|
| Valid request | `204 No Content`, `Content-Type: application/json` |
| Body is not valid JSON, is not an object, has an unknown property, or has an object or array value | `400 Bad Request` |
| Any method except `POST` | `405 Method Not Allowed` |
| Any other path | `404 Not Found` |

Missing fields are read as `null`. Numbers and booleans are coerced to strings. The Email is logged to the console and
nothing is sent.

## Stack

| Part | Choice |
|---|---|
| Framework | Rack 3, served by Puma |
| Test runner | RSpec |
| HTTP Proxy routing | `Deployagram::RSpec.install` (the Deployagram Ruby packages in `LANGUAGES/ruby/deployagram-ruby/packages`) |
| Kafka | none (the Emailer is HTTP only) |

## Run the application

```bash
bundle install
bundle exec puma -p 8080 config.ru   # or run lib/emailer/server.rb from a script
```

## Run the tests

```bash
bundle install
bundle exec rspec
```

Docker must be running. `.env` holds the Deployagram licence key and cloud credentials, and `.deployagram` holds
the licence file. Both are copied from the Node demo and are kept out of git.

The run finds or starts the Collector and the Proxy once, in `before(:suite)`. Each example posts the Proxy
configuration in `before(:each)`, and ends its sequence diagram in `after(:each)`. The names match the Java and
The caller is namespaced as `ORG_ctm_01m33xaqvq0975h46w6bb18098:DontForget`, as AGENTS.md asks for Emailer tests, and the callee is `Emailer`. The Node Emailer demos use `EmailClient`.

## Status

- [x] Application: `lib/emailer/` (Rack app, email parser, Puma server). Checked over plain HTTP: 204, 400, 405 and
  404 responses behave as described above.
- [x] Service tests: `spec/receive_email_spec.rb` and `spec/reject_invalid_email_request_spec.rb`, through the Proxy.
  `bundle exec rspec` passes 3 of 3, and the Collector records the calls under each example's marker.
- [ ] Pipeline (`.github/workflows`), following the Node Emailer's pipeline.

## License Files

You will need to obtain a license to be able to use Deployagram. This can be done through the deployagram.com site.
