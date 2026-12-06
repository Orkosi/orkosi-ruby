# Orkosi Ruby library

The official Ruby library for the [Orkosi](https://orkosi.com) API. Create products, run tasks, publish to social
networks, manage ads and read analytics from your own code or from an agent you run.

- No dependencies: the standard library only. Ruby 3.0 or later.
- Every route of the public API is a method: see the [method reference](API.md).

## Install

Add the gem to your `Gemfile`, straight from this repository:

```ruby
gem "orkosi", git: "https://github.com/Orkosi/orkosi-ruby.git"
```

Then run `bundle install`.

Without Bundler, build the gem from a copy of this repository and install it:

```bash
git clone https://github.com/Orkosi/orkosi-ruby.git
cd orkosi-ruby
gem build orkosi.gemspec
gem install ./orkosi-*.gem
```

## First call

Get an API key ([how](https://orkosi.com/docs/ai-agents)) and keep it in the `ORKOSI_API_KEY` environment variable.

```ruby
require "orkosi"

orkosi = Orkosi.new # reads ORKOSI_API_KEY

me = orkosi.account.me["data"]
puts me

products = orkosi.products.list_products(limit: 10)["data"]

task = orkosi.tasks.create_task(
  product_id: products[0]["id"],
  title: "Add a pricing page with three plans"
)["data"]
puts task["id"], task["status"]
```

The key can be given in the code as well:

```ruby
orkosi = Orkosi.new(ENV["ORKOSI_API_KEY"])
orkosi = Orkosi::Client.new(api_key: ENV["ORKOSI_API_KEY"]) # the same client
```

## How a method is shaped

One reader per area of the API (`account`, `products`, `tasks`, `social`, `ads`, `billing`, `bookings`, `radar`,
`tools` and more), one method per route. The arguments are always in the same order:

1. the values of the route, in order (`get_product(id)`, `update_ad_set(id, set_id, body)`);
2. `body`, a Hash with the JSON to send, when the route takes one;
3. `query`, a Hash with the query parameters, when the route has any. It can always be left out.

Every method returns the parsed JSON answer, as the API sent it: a Hash with string keys, `{ "data" => [...],
"meta" => {...} }` for a list, `{ "data" => {...} }` for one item.

```ruby
orkosi.social.create_social_post(content: "We are live", platforms: ["linkedin"])
orkosi.products.get_product_analytics(42, period: "30d")
```

The braces of the last Hash can be left out, as above. When a route takes both a body and a query, write the
braces of the body so Ruby can tell the two apart:

```ruby
orkosi.bookings.update_booking_appointment("apt_1", { note: "Running late" }, product_id: 42)
```

A route this version does not name yet is one call away:

```ruby
orkosi.request("GET", "/products", query: { limit: 1 })
```

## Errors

A status outside 2xx raises an `Orkosi::Error`:

```ruby
begin
  orkosi.products.get_product(999)
rescue Orkosi::Error => e
  e.status     # 404
  e.code       # "NOT_FOUND", the stable code of the API
  e.message    # "GET /products/999: 404 Product not found"
  e.request_id # quote it when you ask for support
  e.body       # the answer as the API sent it
end
```

When no answer arrives (network, timeout) the error is an `Orkosi::ConnectionError`, a kind of `Orkosi::Error`
with status 0; the failure behind it is in `e.cause`. A call that needs a key and has none raises an
`Orkosi::Error` with the code `NO_API_KEY` before anything is sent.

## Configuration

```ruby
orkosi = Orkosi.new(
  api_key: "ak_...",              # default: ORKOSI_API_KEY
  base_url: "https://orkosi.com", # default: ORKOSI_API_URL, then https://orkosi.com
  timeout: 60,                    # seconds per attempt
  max_retries: 2                  # see below
)
```

Retries: a rate limit (429) is waited out and repeated for any call, following the `Retry-After` header. An
unreachable gateway (502, 503, 504) or a network failure is repeated for a read (GET) only, so a write is never
sent twice.

The library sends its requests with `Net::HTTP`. To send them another way (a proxy, a connection pool, a recorder
in your tests), pass `transport:`, any object that answers `call(method:, url:, headers:, body:, timeout:)` with an
`Orkosi::Response`:

```ruby
canned = lambda do |method:, url:, headers:, body:, timeout:|
  Orkosi::Response.new(200, {}, '{"data":[]}')
end

orkosi = Orkosi.new("ak_test", transport: canned)
orkosi.products.list_products # => { "data" => [] }
```

## Other ways to use Orkosi

- From an AI assistant: the [MCP server](https://orkosi.com/build-with) at `https://orkosi.com/api/v1/public/mcp`.
- The API document: [OpenAPI 3.1](https://orkosi.com/api/v1/public/openapi.json).
- Documentation: [orkosi.com/docs](https://orkosi.com/docs).

## Support

Questions and problems: [orkosi.com/support](https://orkosi.com/support). Service state:
[status.orkosi.com](https://status.orkosi.com).

## License

[MIT](LICENSE)
