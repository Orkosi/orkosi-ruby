# frozen_string_literal: true

require "json"
require "timeout"
require "uri"

require_relative "version"
require_relative "errors"
require_relative "transport"
require_relative "resources"

module Orkosi
  # The client of the Orkosi public API.
  #
  # One reader per area of the API (account, products, tasks, social, ads ...) comes from the generated
  # Orkosi::Resources, one method per route. #request is the call they all make.
  class Client
    include Resources

    DEFAULT_ORIGIN = "https://orkosi.com"
    API_PREFIX = "/api/v1/public"
    USER_AGENT = "orkosi-ruby/#{VERSION}".freeze
    DEFAULT_TIMEOUT = 60
    DEFAULT_MAX_RETRIES = 2
    # Answers that mean "not processed, try again": the rate limit, and a gateway that did not reach the API.
    RETRY_ALWAYS = [429].freeze
    RETRY_WHEN_SAFE = [502, 503, 504].freeze
    MAX_RETRY_WAIT = 30.0
    NO_API_KEY = "No API key: pass api_key or set ORKOSI_API_KEY. " \
                 "See https://orkosi.com/docs/ai-agents for how to get one."

    attr_reader :api_key, :base_url, :timeout, :max_retries

    # @param key [String, nil] the API key (ak_...); the same as api_key:
    # @param api_key [String, nil] defaults to the ORKOSI_API_KEY environment variable
    # @param base_url [String, nil] the server address; defaults to ORKOSI_API_URL, then https://orkosi.com
    # @param timeout [Numeric, nil] seconds one attempt may take; nil for no limit
    # @param max_retries [Integer] repeats after a rate limit (any call) or an unreachable gateway (GET only)
    # @param transport [#call, nil] sends one request and answers an Orkosi::Response (see Orkosi::Transport)
    # @param sleep [#call, nil] waits the given number of seconds between two attempts
    def initialize(key = nil, api_key: nil, base_url: nil, timeout: DEFAULT_TIMEOUT,
                   max_retries: DEFAULT_MAX_RETRIES, transport: nil, sleep: nil)
      unless timeout.nil? || (timeout.is_a?(Numeric) && timeout.positive?)
        raise ArgumentError, "timeout is a positive number of seconds, or nil for no limit"
      end
      unless max_retries.is_a?(Integer) && max_retries >= 0
        raise ArgumentError, "max_retries is zero or a positive whole number"
      end

      @api_key = first_present(key, api_key, ENV["ORKOSI_API_KEY"])
      @base_url = api_base(first_present(base_url, ENV["ORKOSI_API_URL"]) || DEFAULT_ORIGIN)
      @timeout = timeout
      @max_retries = max_retries
      @transport = transport || Transport.new
      @sleep = sleep || Kernel.method(:sleep)
      attach_resources
    end

    # One call to the API. The generated methods use it; it is also the way to reach a route this version of the
    # library does not name yet.
    #
    # @param method [String, Symbol] GET, POST, PATCH, PUT or DELETE
    # @param path [String] the route under /api/v1/public, for example "/products"
    # @param query [Hash, nil] the query parameters
    # @param body [Object, nil] the JSON to send, usually a Hash
    # @param auth [Boolean] false for the routes that take no key (signup, health)
    # @return [Object, nil] the parsed JSON answer, or nil when the answer has no content
    # @raise [Orkosi::Error] when the answer is outside 2xx, or the call needs a key and has none
    # @raise [Orkosi::ConnectionError] when no answer arrived
    def request(method, path, query: nil, body: nil, auth: true)
      verb = method.to_s.upcase
      route = path.to_s.start_with?("/") ? path.to_s : "/#{path}"
      raise Error.new(NO_API_KEY, code: "NO_API_KEY") if auth && @api_key.nil?

      headers = { "Accept" => "application/json", "User-Agent" => USER_AGENT }
      headers["Authorization"] = "Bearer #{@api_key}" if auth
      headers["Content-Type"] = "application/json" unless body.nil?
      payload = body.nil? ? nil : JSON.generate(body)
      url = @base_url + route + query_string(query)

      attempt = 0
      loop do
        last = attempt >= @max_retries
        response = deliver(verb, route, url, headers, payload, repeat: verb == "GET" && !last)
        again = response.nil? || RETRY_ALWAYS.include?(response.status) ||
                (verb == "GET" && RETRY_WHEN_SAFE.include?(response.status))
        return read_answer(response, verb, route) unless again && !last

        @sleep.call(retry_wait(response, attempt))
        attempt += 1
      end
    end

    # The key stays out of logs and consoles.
    def inspect
      "#<#{self.class.name} base_url=#{@base_url.inspect} api_key=#{@api_key ? '[set]' : '[none]'}>"
    end

    private

    def first_present(*values)
      values.each do |value|
        text = value.to_s.strip
        return text unless text.empty?
      end
      nil
    end

    # The address of the API from a server address: https://orkosi.com becomes https://orkosi.com/api/v1/public.
    def api_base(origin)
      clean = origin.to_s.strip.sub(%r{/+\z}, "")
      address = begin
        URI.parse(clean)
      rescue URI::InvalidURIError
        nil
      end
      unless address.is_a?(URI::HTTP) && address.host
        raise ArgumentError, "the server address is an http or https URL, got #{origin.inspect}"
      end

      clean.end_with?(API_PREFIX) ? clean : clean + API_PREFIX
    end

    # Query parameters as the API reads them: empty values are left out, a list of scalars repeats the key,
    # anything else (a Hash, a list of Hashes) is sent as one JSON string.
    def query_string(query)
      return "" if query.nil?
      raise ArgumentError, "query is a Hash, got #{query.class}" unless query.respond_to?(:each_pair)

      pairs = []
      query.each_pair do |key, value|
        next if value.nil?

        if value.is_a?(Array) && value.all? { |item| scalar?(item) }
          value.each { |item| pairs << [key.to_s, item.to_s] }
        else
          pairs << [key.to_s, scalar?(value) ? value.to_s : JSON.generate(value)]
        end
      end
      pairs.empty? ? "" : "?#{URI.encode_www_form(pairs)}"
    end

    def scalar?(value)
      case value
      when String, Symbol, Integer, Float, true, false then true
      else false
      end
    end

    # One attempt. A request that never got an answer is repeated only when repeating it cannot act twice: then
    # this answers nil instead of raising.
    def deliver(verb, route, url, headers, payload, repeat:)
      response = begin
        @transport.call(method: verb, url: url, headers: headers.dup, body: payload, timeout: @timeout)
      rescue StandardError => e
        return nil if repeat

        why = e.is_a?(Timeout::Error) ? "no answer within #{@timeout} s" : e.message
        raise ConnectionError, "#{verb} #{route}: #{why}"
      end
      return response if response.is_a?(Response)

      raise TypeError, "a transport answers an Orkosi::Response, got #{response.class}"
    end

    # Seconds before the next attempt: the Retry-After header when it is a number, else 0.5 s doubling.
    def retry_wait(response, attempt)
      header = response&.header("retry-after").to_s.strip
      seconds = header.empty? ? nil : Float(header, exception: false)
      wait = seconds&.finite? ? seconds : 0.5 * (2**attempt)
      wait.clamp(0.0, MAX_RETRY_WAIT)
    end

    # The JSON of an answer, or nil when it has no content or is not JSON (a gateway's HTML or plain text).
    def parse_json(text)
      return nil if text.strip.empty?

      JSON.parse(text)
    rescue JSON::ParserError, EncodingError
      nil
    end

    def read_answer(response, verb, route)
      text = response.body.to_s
      text = text.scrub unless text.valid_encoding?
      json = parse_json(text)
      return json if (200..299).cover?(response.status)

      # The public API answers { error, code }; a gateway in front of it may answer { error: { message, code } }
      # or text.
      top = json.is_a?(Hash) ? json : {}
      nested = top["error"].is_a?(Hash) ? top["error"] : {}
      said = [nested["message"], top["error"], response.reason, "request failed"]
      message = said.find { |words| words.is_a?(String) && !words.strip.empty? }
      raise Error.new(
        "#{verb} #{route}: #{response.status} #{message}",
        status: response.status,
        code: nested["code"] || top["code"],
        body: json.nil? ? text : json,
        request_id: response.header("x-request-id")
      )
    end
  end
end
