# frozen_string_literal: true

require "net/http"
require "timeout"
require "uri"

module Orkosi
  # What a transport answers: the status, the headers and the body as text.
  class Response
    attr_reader :status, :headers, :body, :reason

    # @param status [Integer] the HTTP status
    # @param headers [Hash] the headers of the answer, in any letter case
    # @param body [String, nil] the body as text
    # @param reason [String, nil] the words after the status ("Not Found"), when the transport knows them
    def initialize(status, headers = {}, body = nil, reason = nil)
      @status = Integer(status)
      @headers = {}
      (headers || {}).each { |name, value| @headers[name.to_s.downcase] = Array(value).join(", ") }
      @body = body.to_s
      @reason = reason
    end

    # One header by name, whatever its letter case; nil when the answer does not carry it.
    def header(name)
      @headers[name.to_s.downcase]
    end
  end

  # The default transport: one Net::HTTP request per call, nothing kept between calls.
  #
  # A transport is any object that answers
  #   call(method:, url:, headers:, body:, timeout:)
  # with an Orkosi::Response, and raises when no answer arrived. Pass your own to Orkosi::Client.new(transport: ...).
  class Transport
    # Net::HTTP leaves the length out when there is no body; these methods are sent with a length of zero instead.
    WITH_LENGTH = %w[POST PUT PATCH].freeze

    # @param method [String] GET, POST, PATCH, PUT or DELETE
    # @param url [String] the full address, query included
    # @param headers [Hash{String => String}]
    # @param body [String, nil] the JSON text to send
    # @param timeout [Numeric, nil] seconds the whole attempt may take; nil for no limit
    # @return [Orkosi::Response]
    def call(method:, url:, headers:, body:, timeout:)
      uri = URI.parse(url)
      request = Net::HTTPGenericRequest.new(method, !body.nil?, true, uri.request_uri, headers)
      if body.nil?
        request["Content-Length"] = "0" if WITH_LENGTH.include?(method)
      else
        request.body = body
      end
      answer = Timeout.timeout(timeout) { connection(uri, timeout).start { |http| http.request(request) } }
      found = {}
      answer.each_header { |name, value| found[name] = value }
      Response.new(answer.code, found, answer.body.to_s.dup.force_encoding(Encoding::UTF_8), answer.message)
    end

    private

    def connection(uri, timeout)
      http = Net::HTTP.new(uri.hostname, uri.port)
      http.use_ssl = uri.scheme == "https"
      # The client decides what is repeated. Left alone, Net::HTTP repeats a PUT or a DELETE once on its own.
      http.max_retries = 0
      http.open_timeout = timeout
      http.read_timeout = timeout
      http.write_timeout = timeout
      http
    end
  end
end
