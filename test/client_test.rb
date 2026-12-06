# frozen_string_literal: true

require "test_helper"

class ClientTest < Minitest::Test
  include TestSupport

  def test_a_call_carries_the_key_the_library_name_and_the_route_under_the_api_prefix
    transport = FakeTransport.new({ body: { "data" => { "plan" => "free" } } })
    answer = client(transport).account.me

    assert_equal({ "data" => { "plan" => "free" } }, answer)
    call = transport.calls.first
    assert_equal "https://orkosi.com/api/v1/public/me", call[:url]
    assert_equal "GET", call[:method]
    assert_equal "Bearer ak_test", call[:headers]["Authorization"]
    assert_equal "application/json", call[:headers]["Accept"]
    assert_match(%r{\Aorkosi-ruby/\d+\.\d+\.\d+\z}, call[:headers]["User-Agent"])
    assert_equal "orkosi-ruby/#{Orkosi::VERSION}", call[:headers]["User-Agent"]
    assert_nil call[:body]
    refute call[:headers].key?("Content-Type")
    assert_equal 60, call[:timeout]
  end

  def test_path_values_are_percent_encoded_in_the_order_of_the_route
    transport = FakeTransport.new({})
    orkosi = client(transport)

    orkosi.products.get_product("a/b c")
    assert_equal "https://orkosi.com/api/v1/public/products/a%2Fb%20c", transport.calls[0][:url]

    orkosi.companies.remove_company_member(7, "u?1&x=ü")
    assert_equal "https://orkosi.com/api/v1/public/companies/7/members/u%3F1%26x%3D%C3%BC", transport.calls[1][:url]
    assert_equal "DELETE", transport.calls[1][:method]

    orkosi.products.get_product(:"keep-._~")
    assert_equal "https://orkosi.com/api/v1/public/products/keep-._~", transport.calls[2][:url]
  end

  def test_a_missing_path_value_is_refused_before_anything_is_sent
    transport = FakeTransport.new({})
    orkosi = client(transport)

    assert_raises(ArgumentError) { orkosi.products.get_product(nil) }
    assert_raises(ArgumentError) { orkosi.products.archive_product("") }
    assert_empty transport.calls
  end

  def test_the_body_is_sent_as_json
    transport = FakeTransport.new({})
    orkosi = client(transport)

    orkosi.products.update_product("p1", { name: "Shop", tags: %w[a b], live: true })
    call = transport.calls[0]
    assert_equal "PATCH", call[:method]
    assert_equal "https://orkosi.com/api/v1/public/products/p1", call[:url]
    assert_equal "application/json", call[:headers]["Content-Type"]
    assert_equal({ "name" => "Shop", "tags" => %w[a b], "live" => true }, JSON.parse(call[:body]))

    # Ruby reads trailing key: value pairs as the last Hash, so the braces can be left out.
    orkosi.tasks.create_task(product_id: 3, title: "Add a pricing page")
    assert_equal({ "product_id" => 3, "title" => "Add a pricing page" }, JSON.parse(transport.calls[1][:body]))

    # A body the route does not demand can be left out: nothing is sent.
    orkosi.protocols.run_protocol(5)
    assert_equal "POST", transport.calls[2][:method]
    assert_nil transport.calls[2][:body]
    refute transport.calls[2][:headers].key?("Content-Type")

    # The body comes before the query.
    orkosi.bookings.update_booking_appointment("apt 1", { note: "Late" }, { product_id: 9 })
    call = transport.calls[3]
    assert_equal "https://orkosi.com/api/v1/public/bookings/appointments/apt%201?product_id=9", call[:url]
    assert_equal({ "note" => "Late" }, JSON.parse(call[:body]))
  end

  def test_the_query_follows_the_three_rules
    transport = FakeTransport.new({})
    client(transport).products.list_products(
      limit: 5,
      status: nil,
      archived: false,
      live: true,
      tag: %w[a b],
      ids: [1, 2],
      filters: [{ dim: "page" }],
      range: { from: "2026-01-01" },
      q: "a b&c",
      order: :newest
    )

    pairs = query_pairs(transport.calls[0][:url])
    values = ->(name) { pairs.select { |key, _| key == name }.map(&:last) }
    # Empty values are left out; booleans are true and false.
    assert_equal ["5"], values.call("limit")
    assert_empty values.call("status")
    assert_equal ["false"], values.call("archived")
    assert_equal ["true"], values.call("live")
    # A list of scalars repeats the key.
    assert_equal %w[a b], values.call("tag")
    assert_equal %w[1 2], values.call("ids")
    # Anything else is one JSON string.
    assert_equal ['[{"dim":"page"}]'], values.call("filters")
    assert_equal ['{"from":"2026-01-01"}'], values.call("range")
    assert_equal ["a b&c"], values.call("q")
    assert_equal ["newest"], values.call("order")
    assert_includes transport.calls[0][:url], "q=a+b%26c"

    client(transport).products.list_products
    assert_equal "https://orkosi.com/api/v1/public/products", transport.calls[1][:url]
    client(transport).products.list_products({ status: nil })
    assert_equal "https://orkosi.com/api/v1/public/products", transport.calls[2][:url]
  end

  def test_signup_needs_no_key_and_every_other_call_refuses_to_leave_without_one
    transport = FakeTransport.new({ status: 201, body: { "data" => { "api_key" => "ak_new" } } })
    with_env("ORKOSI_API_KEY" => nil) do
      orkosi = Orkosi::Client.new(api_key: "", transport: transport)
      assert_nil orkosi.api_key

      error = assert_raises(Orkosi::Error) { orkosi.account.me }
      assert_equal "NO_API_KEY", error.code
      assert_equal 0, error.status
      assert_match(/ORKOSI_API_KEY/, error.message)
      assert_empty transport.calls

      assert_equal({ "data" => { "api_key" => "ak_new" } }, orkosi.account.signup({ email: "ada@example.com" }))
      signup = transport.calls.last
      assert_equal "https://orkosi.com/api/v1/public/signup", signup[:url]
      assert_equal "POST", signup[:method]
      refute signup[:headers].key?("Authorization")

      orkosi.meta.health
      orkosi.tools.list_free_tools(lang: "pt")
      refute(transport.calls.any? { |call| call[:headers].key?("Authorization") })
      assert_equal 3, transport.calls.length
    end
  end

  def test_the_key_and_the_server_default_to_the_environment
    transport = FakeTransport.new({})
    with_env("ORKOSI_API_KEY" => "ak_from_env", "ORKOSI_API_URL" => "http://localhost:3000") do
      orkosi = Orkosi.new(transport: transport)
      assert_equal "ak_from_env", orkosi.api_key
      assert_equal "http://localhost:3000/api/v1/public", orkosi.base_url
      orkosi.account.me
      assert_equal "Bearer ak_from_env", transport.calls[0][:headers]["Authorization"]
      assert_equal "http://localhost:3000/api/v1/public/me", transport.calls[0][:url]

      given = Orkosi.new("ak_given", base_url: "https://example.test", transport: transport)
      assert_equal "ak_given", given.api_key
      assert_equal "https://example.test/api/v1/public", given.base_url
    end
    with_env("ORKOSI_API_KEY" => nil, "ORKOSI_API_URL" => nil) do
      assert_equal "https://orkosi.com/api/v1/public", Orkosi.new("ak_given").base_url
    end
  end

  def test_an_error_answer_becomes_an_error_with_the_status_the_code_and_the_request_id
    transport = FakeTransport.new(
      { status: 404, body: { "error" => "Product not found", "code" => "NOT_FOUND" },
        headers: { "X-Request-Id" => "req_1" } }
    )
    error = assert_raises(Orkosi::Error) { client(transport).products.get_product(9) }

    refute_kind_of Orkosi::ConnectionError, error
    assert_kind_of StandardError, error
    assert_equal 404, error.status
    assert_equal "NOT_FOUND", error.code
    assert_equal "req_1", error.request_id
    assert_equal({ "error" => "Product not found", "code" => "NOT_FOUND" }, error.body)
    assert_equal "GET /products/9: 404 Product not found", error.message
    assert_equal 1, transport.calls.length
  end

  def test_a_nested_error_and_an_answer_that_is_not_json_are_read_too
    nested = FakeTransport.new(
      { status: 422, body: { "error" => { "message" => "Title is required", "code" => "VALIDATION_ERROR" } } }
    )
    error = assert_raises(Orkosi::Error) { client(nested).tasks.create_task({}) }
    assert_equal 422, error.status
    assert_equal "VALIDATION_ERROR", error.code
    assert_equal "POST /tasks: 422 Title is required", error.message
    assert_nil error.request_id

    html = FakeTransport.new({ status: 500, body: "<html>Bad gateway</html>" })
    error = assert_raises(Orkosi::Error) { client(html).tasks.create_task({ title: "x" }) }
    assert_equal 500, error.status
    assert_nil error.code
    assert_equal "<html>Bad gateway</html>", error.body
    assert_equal "POST /tasks: 500 request failed", error.message
  end

  def test_a_rate_limit_is_waited_out_and_repeated_for_any_method_up_to_max_retries
    limited = { status: 429, body: { "error" => "Slow down", "code" => "RATE_LIMITED" },
                headers: { "Retry-After" => "3" } }
    first = FakeTransport.new(limited, { status: 201, body: { "data" => { "id" => 1 } } })
    assert_equal({ "data" => { "id" => 1 } }, client(first).tasks.create_task({ title: "x" }))
    assert_equal 2, first.calls.length
    assert_equal [3.0], @waits
    assert_equal first.calls[0][:body], first.calls[1][:body]

    always = FakeTransport.new(limited)
    error = assert_raises(Orkosi::Error) { client(always, max_retries: 1).tasks.create_task({ title: "x" }) }
    assert_equal 429, error.status
    assert_equal "RATE_LIMITED", error.code
    assert_equal 2, always.calls.length

    never = FakeTransport.new(limited)
    assert_raises(Orkosi::Error) { client(never, max_retries: 0).tasks.create_task({ title: "x" }) }
    assert_equal 1, never.calls.length
    assert_empty @waits
  end

  def test_an_unreachable_gateway_is_repeated_for_a_read_and_never_for_a_write
    down = { status: 503, body: "upstream down", headers: { "retry-after" => "0" } }
    read = FakeTransport.new(down, { body: { "data" => [] } })
    assert_equal({ "data" => [] }, client(read).products.list_products)
    assert_equal 2, read.calls.length

    [502, 503, 504].each do |status|
      every = FakeTransport.new({ status: status, body: "" })
      error = assert_raises(Orkosi::Error) { client(every).products.list_products }
      assert_equal status, error.status
      assert_equal 3, every.calls.length, "a read is sent once and repeated twice by default"
    end

    write = FakeTransport.new(down)
    error = assert_raises(Orkosi::Error) { client(write).products.create_product({ name: "x" }) }
    assert_equal 503, error.status
    assert_equal "upstream down", error.body
    assert_equal 1, write.calls.length
    assert_empty @waits

    # Only a GET is a read: a DELETE and a PUT are sent once.
    remove = FakeTransport.new(down)
    assert_raises(Orkosi::Error) { client(remove).products.archive_product(1) }
    assert_equal 1, remove.calls.length
    put = FakeTransport.new(down)
    assert_raises(Orkosi::Error) { client(put).radar.save_brand_radar_monitor({ product_slug: "shop" }) }
    assert_equal 1, put.calls.length
  end

  def test_the_wait_is_retry_after_when_present_else_half_a_second_doubling_never_more_than_thirty
    down = FakeTransport.new({ status: 503, body: "" })
    assert_raises(Orkosi::Error) { client(down, max_retries: 3).products.list_products }
    assert_equal [0.5, 1.0, 2.0], @waits

    long = FakeTransport.new({ status: 429, headers: { "Retry-After" => "120" } }, {})
    client(long).products.list_products
    assert_equal [30.0], @waits

    dated = FakeTransport.new({ status: 429, headers: { "Retry-After" => "Wed, 21 Oct 2026 07:28:00 GMT" } }, {})
    client(dated).products.list_products
    assert_equal [0.5], @waits

    backoff = FakeTransport.new({ status: 503, body: "" })
    assert_raises(Orkosi::Error) { client(backoff, max_retries: 8).products.list_products }
    assert_equal [0.5, 1.0, 2.0, 4.0, 8.0, 16.0, 30.0, 30.0], @waits
  end

  def test_a_network_failure_on_a_write_is_a_connection_error_raised_once
    transport = FakeTransport.new(SocketError.new("getaddrinfo: nodename nor servname provided"))
    error = assert_raises(Orkosi::ConnectionError) { client(transport).tasks.create_task({ title: "x" }) }

    assert_kind_of Orkosi::Error, error
    assert_equal 0, error.status
    assert_equal "CONNECTION_ERROR", error.code
    assert_nil error.body
    assert_kind_of SocketError, error.cause
    assert_match(%r{\APOST /tasks: getaddrinfo}, error.message)
    assert_equal 1, transport.calls.length
    assert_empty @waits
  end

  def test_a_network_failure_on_a_read_is_repeated_then_raised
    failing = FakeTransport.new(Errno::ECONNREFUSED.new)
    error = assert_raises(Orkosi::ConnectionError) { client(failing).products.list_products }
    assert_equal 0, error.status
    assert_equal 3, failing.calls.length
    assert_equal [0.5, 1.0], @waits

    recovering = FakeTransport.new(Errno::ECONNRESET.new, { body: { "data" => [1] } })
    assert_equal({ "data" => [1] }, client(recovering).products.list_products)
    assert_equal 2, recovering.calls.length

    slow = FakeTransport.new(Timeout::Error.new("execution expired"))
    error = assert_raises(Orkosi::ConnectionError) { client(slow, timeout: 5, max_retries: 0).account.me }
    assert_equal "GET /me: no answer within 5 s", error.message
    assert_equal 5, slow.calls[0][:timeout]
  end

  def test_the_server_address_is_an_option_with_or_without_the_api_prefix
    transport = FakeTransport.new({})
    client(transport, base_url: "http://localhost:3000/").meta.health
    assert_equal "http://localhost:3000/api/v1/public/health", transport.calls[0][:url]

    client(transport, base_url: "http://localhost:3000/api/v1/public").request("GET", "/me")
    assert_equal "http://localhost:3000/api/v1/public/me", transport.calls[1][:url]

    client(transport, base_url: "https://staging.example.test/api/v1/public//").account.me
    assert_equal "https://staging.example.test/api/v1/public/me", transport.calls[2][:url]

    assert_raises(ArgumentError) { client(transport, base_url: "localhost:3000") }
  end

  def test_an_empty_answer_is_nil
    assert_nil client(FakeTransport.new({ status: 204 })).tasks.cancel_task(4)
    assert_nil client(FakeTransport.new({ status: 200, body: "" })).meta.health
    assert_nil client(FakeTransport.new({ status: 200, body: "plain text" })).meta.health
  end

  def test_the_generic_call_reaches_a_route_this_version_does_not_name
    transport = FakeTransport.new({ body: { "data" => [] } })
    orkosi = client(transport)

    assert_equal({ "data" => [] }, orkosi.request("GET", "/products", query: { limit: 1 }))
    assert_equal "https://orkosi.com/api/v1/public/products?limit=1", transport.calls[0][:url]

    orkosi.request(:post, "new/route", body: { a: 1 }, auth: false)
    call = transport.calls[1]
    assert_equal "POST", call[:method]
    assert_equal "https://orkosi.com/api/v1/public/new/route", call[:url]
    assert_equal '{"a":1}', call[:body]
    refute call[:headers].key?("Authorization")
  end

  def test_every_area_of_the_api_is_on_the_client
    orkosi = client(FakeTransport.new({}))

    %i[account products tasks social ads billing tools bookings].each do |area|
      assert_includes Orkosi::Resources::AREAS, area
    end
    Orkosi::Resources::AREAS.each do |area|
      assert_kind_of Orkosi::Resource, orkosi.public_send(area), area.to_s
      refute_empty orkosi.public_send(area).public_methods(false), area.to_s
    end
    assert_respond_to orkosi.social, :create_social_post
    assert_equal 3, orkosi.ads.method(:update_ad_set).arity
    assert_equal(-2, orkosi.products.method(:get_product_analytics).arity)
  end

  def test_the_client_is_made_three_ways_and_checks_its_options
    transport = FakeTransport.new({})
    assert_instance_of Orkosi::Client, Orkosi.new("ak_a", transport: transport)
    assert_equal "ak_a", Orkosi.new("ak_a").api_key
    assert_equal "ak_b", Orkosi::Client.new(api_key: "ak_b").api_key
    assert_equal 60, Orkosi.new("ak_a").timeout
    assert_equal 2, Orkosi.new("ak_a").max_retries
    assert_equal 5, Orkosi.new("ak_a", timeout: 5, max_retries: 0).timeout

    assert_raises(ArgumentError) { Orkosi.new("ak_a", timeout: 0) }
    assert_raises(ArgumentError) { Orkosi.new("ak_a", max_retries: -1) }
    assert_raises(ArgumentError) { client(transport).products.list_products("limit=1") }
  end

  def test_the_transport_is_any_callable_that_answers_a_response
    seen = nil
    canned = lambda do |method:, url:, headers:, body:, timeout:|
      seen = [method, url, headers["User-Agent"], body, timeout]
      Orkosi::Response.new(200, { "X-Request-Id" => %w[a b] }, '{"data":[]}', "OK")
    end
    assert_equal({ "data" => [] }, Orkosi.new("ak_test", transport: canned, timeout: 7).products.list_products)
    assert_equal ["GET", "https://orkosi.com/api/v1/public/products", "orkosi-ruby/#{Orkosi::VERSION}", nil, 7], seen

    response = Orkosi::Response.new("404", { "X-Request-Id" => "req_1", :"Retry-After" => 2 }, nil)
    assert_equal 404, response.status
    assert_equal "req_1", response.header("x-request-id")
    assert_equal "2", response.header("RETRY-AFTER")
    assert_nil response.header("etag")
    assert_equal "", response.body

    wrong = ->(**_request) { [200, {}, "{}"] }
    assert_raises(TypeError) { Orkosi.new("ak_test", transport: wrong).account.me }
  end

  def test_the_key_stays_out_of_inspect
    orkosi = Orkosi.new("ak_secret_value")
    refute_includes orkosi.inspect, "ak_secret_value"
    refute_includes orkosi.products.inspect, "ak_secret_value"
  end

  def test_the_version_is_the_one_of_the_manifest_and_the_gem_needs_nothing_else
    manifest = Gem::Specification.load(File.expand_path("../orkosi.gemspec", __dir__))

    assert_match(/\A\d+\.\d+\.\d+\z/, Orkosi::VERSION)
    assert_match(/\A\d+\.\d+\.\d+\z/, Orkosi::API_VERSION)
    assert_equal Orkosi::VERSION, manifest.version.to_s
    assert_equal "orkosi", manifest.name
    assert_empty manifest.runtime_dependencies
  end
end
