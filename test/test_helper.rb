# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))

require "json"
require "minitest/autorun"
require "orkosi"

# The tests never read the settings of the person who runs them; a test that needs one sets it with with_env.
ENV.delete("ORKOSI_API_KEY")
ENV.delete("ORKOSI_API_URL")

# A transport that records what it was asked and answers from a queue; the last answer is repeated for ever.
# An answer is { status:, body:, headers: } (every part optional) or an exception to raise.
class FakeTransport
  attr_reader :calls

  def initialize(*answers)
    @answers = answers
    @calls = []
  end

  def call(**request)
    @calls << request
    answer = @answers.length > 1 ? @answers.shift : @answers.first
    raise answer if answer.is_a?(Exception)

    answer ||= {}
    status = answer.fetch(:status, 200)
    body = answer.fetch(:body, { "data" => {} })
    text = body.is_a?(String) ? body : JSON.generate(body)
    Orkosi::Response.new(status, answer.fetch(:headers, {}), status == 204 ? "" : text)
  end
end

module TestSupport
  # A client with a key, a fake transport and a sleep that only records how long it was asked to wait.
  def client(transport, **options)
    @waits = []
    Orkosi::Client.new(api_key: "ak_test", transport: transport, sleep: ->(seconds) { @waits << seconds }, **options)
  end

  # Runs the block with the environment variables set as given (nil removes one), then puts them back.
  def with_env(values)
    before = values.keys.to_h { |name| [name, ENV.fetch(name, nil)] }
    values.each { |name, value| ENV[name] = value }
    yield
  ensure
    before.each { |name, value| ENV[name] = value }
  end

  # The query of a recorded call, as the pairs the server would read.
  def query_pairs(url)
    URI.decode_www_form(URI.parse(url).query.to_s)
  end
end
