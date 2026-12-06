# frozen_string_literal: true

require "test_helper"
require "socket"

# The default transport (Net::HTTP), against a server on this machine: nothing leaves it.
class TransportTest < Minitest::Test
  # Answers every connection with what the block returns for the request it read: the text of an HTTP answer,
  # :hang to keep the connection open without answering, :drip to answer one byte at a time without ever
  # finishing, or :drop to close it without a word.
  class LocalServer
    attr_reader :requests

    def initialize(&handler)
      @handler = handler
      @requests = []
      @held = []
      @server = TCPServer.new("127.0.0.1", 0)
      @threads = [Thread.new { serve }]
    end

    def origin
      "http://127.0.0.1:#{@server.addr[1]}"
    end

    def close
      @threads.each(&:kill).each(&:join)
      (@held + [@server]).each { |socket| socket.close unless socket.closed? }
    end

    private

    def serve
      loop do
        socket = @server.accept
        @requests << read_request(socket)
        reply = @handler.call(@requests.last)
        if %i[hang drip].include?(reply)
          @held << socket
          @threads << Thread.new { drip(socket) } if reply == :drip
          next
        end
        socket.write(reply) if reply.is_a?(String)
        socket.close
      end
    end

    # Headers at once, then a byte every 50 ms for five seconds: no single read is slow, the answer as a whole
    # never arrives.
    def drip(socket)
      socket.write("HTTP/1.1 200 OK\r\nContent-Length: 100000\r\nConnection: close\r\n\r\n")
      100.times do
        socket.write(" ")
        sleep 0.05
      end
      socket.close
    rescue SystemCallError, IOError
      nil
    end

    def read_request(socket)
      line = socket.gets.to_s.strip
      headers = {}
      while (header = socket.gets) && !header.strip.empty?
        name, value = header.split(":", 2)
        headers[name.downcase] = value.strip
      end
      length = headers["content-length"].to_i
      { line: line, headers: headers, body: length.positive? ? socket.read(length) : nil }
    end
  end

  NOT_FOUND = '{"error":"Product not found","code":"NOT_FOUND"}'

  # The text of an HTTP answer.
  def http(status, body, headers = {})
    lines = ["HTTP/1.1 #{status}", "Content-Length: #{body.bytesize}", "Connection: close"]
    headers.each { |name, value| lines << "#{name}: #{value}" }
    "#{lines.join("\r\n")}\r\n\r\n#{body}"
  end

  # Runs the block with a local server that answers what the handler returns.
  def serving(handler)
    server = LocalServer.new(&handler)
    yield server
  ensure
    server&.close
  end

  # A client of the local server, with the transport the library ships.
  def wire(server, **options)
    Orkosi::Client.new("ak_wire", base_url: server.origin, **options)
  end

  def test_a_call_goes_over_the_wire_with_its_headers_and_comes_back_parsed
    answer = http("200 OK", '{"data":{"name":"Café"}}', { "Content-Type" => "application/json; charset=utf-8" })
    serving(->(_) { answer }) do |server|
      assert_equal({ "data" => { "name" => "Café" } }, wire(server).products.update_product("a b", { name: "Café" }))

      request = server.requests.first
      assert_equal "PATCH /api/v1/public/products/a%20b HTTP/1.1", request[:line]
      assert_equal "Bearer ak_wire", request[:headers]["authorization"]
      assert_equal "orkosi-ruby/#{Orkosi::VERSION}", request[:headers]["user-agent"]
      assert_equal "application/json", request[:headers]["accept"]
      assert_equal "application/json", request[:headers]["content-type"]
      assert_equal({ "name" => "Café" }, JSON.parse(request[:body].force_encoding(Encoding::UTF_8)))
    end
  end

  def test_a_write_without_a_body_says_its_length_is_zero
    serving(->(_) { http("200 OK", '{"data":{}}') }) do |server|
      wire(server).social.publish_social_post(3)
      assert_equal "POST /api/v1/public/social/posts/3/publish HTTP/1.1", server.requests[0][:line]
      assert_equal "0", server.requests[0][:headers]["content-length"]
      refute server.requests[0][:headers].key?("content-type")

      wire(server).products.list_products(limit: 2, tag: %w[a b])
      assert_equal "GET /api/v1/public/products?limit=2&tag=a&tag=b HTTP/1.1", server.requests[1][:line]
      refute server.requests[1][:headers].key?("content-length")
    end
  end

  def test_an_error_answer_carries_the_request_id_and_the_words_of_the_status
    serving(->(_) { http("404 Not Found", NOT_FOUND, { "X-Request-Id" => "req_9" }) }) do |server|
      error = assert_raises(Orkosi::Error) { wire(server).products.get_product(9) }
      assert_equal 404, error.status
      assert_equal "NOT_FOUND", error.code
      assert_equal "req_9", error.request_id
      assert_equal "GET /products/9: 404 Product not found", error.message
    end
    serving(->(_) { http("503 Service Unavailable", "upstream down") }) do |server|
      error = assert_raises(Orkosi::Error) { wire(server, max_retries: 0).products.list_products }
      assert_equal "GET /products: 503 Service Unavailable", error.message
      assert_equal "upstream down", error.body
    end
  end

  def test_an_empty_answer_is_nil
    serving(->(_) { "HTTP/1.1 204 No Content\r\nConnection: close\r\n\r\n" }) do |server|
      assert_nil wire(server).tasks.cancel_task(1)
    end
  end

  def test_no_answer_within_the_timeout_is_a_connection_error
    serving(->(_) { :hang }) do |server|
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      error = assert_raises(Orkosi::ConnectionError) { wire(server, timeout: 0.3).tasks.create_task({ title: "x" }) }

      assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started, :<, 5
      assert_equal 0, error.status
      assert_equal "POST /tasks: no answer within 0.3 s", error.message
      assert_kind_of Timeout::Error, error.cause
      assert_equal 1, server.requests.length
    end
  end

  def test_the_timeout_is_for_the_whole_attempt_not_for_each_read
    serving(->(_) { :drip }) do |server|
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      error = assert_raises(Orkosi::ConnectionError) { wire(server, timeout: 0.4, max_retries: 0).account.me }

      assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started, :<, 3
      assert_equal "GET /me: no answer within 0.4 s", error.message
    end
  end

  def test_a_dropped_connection_is_a_connection_error_and_only_a_read_is_repeated
    serving(->(_) { :drop }) do |server|
      # Net::HTTP would repeat a DELETE and a PUT on its own; the library switches that off.
      assert_raises(Orkosi::ConnectionError) { wire(server).products.archive_product(1) }
      assert_equal 1, server.requests.length
      assert_raises(Orkosi::ConnectionError) { wire(server).radar.save_brand_radar_monitor({ product_slug: "s" }) }
      assert_equal 2, server.requests.length

      # A read is repeated by the library and only by it: sent once, then max_retries times.
      waits = []
      reader = wire(server, max_retries: 2, sleep: ->(seconds) { waits << seconds })
      assert_raises(Orkosi::ConnectionError) { reader.products.list_products }
      assert_equal 5, server.requests.length
      assert_equal [0.5, 1.0], waits
    end
  end

  def test_a_closed_port_is_a_connection_error
    closed = TCPServer.new("127.0.0.1", 0)
    port = closed.addr[1]
    closed.close

    orkosi = Orkosi::Client.new("ak_wire", base_url: "http://127.0.0.1:#{port}", max_retries: 0)
    error = assert_raises(Orkosi::ConnectionError) { orkosi.account.me }
    assert_equal 0, error.status
    assert_match(%r{\AGET /me: }, error.message)
    refute_nil error.cause
  end
end
