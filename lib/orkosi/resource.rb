# frozen_string_literal: true

module Orkosi
  # One area of the API (products, tasks, social ...). The classes under lib/orkosi/resources are generated on top
  # of it: each of their methods is one call to Orkosi::Client#request.
  class Resource
    def initialize(client)
      @client = client
    end

    def inspect
      "#<#{self.class.name}>"
    end

    private

    # A value of the route, percent-encoded. A missing value is refused here: an empty one would silently turn
    # /products/{id} into /products, which is another route.
    def e(value)
      text = value.to_s
      raise ArgumentError, "a value of the route is missing (nil or empty)" if text.empty?

      as_sent = [Encoding::UTF_8, Encoding::BINARY].include?(text.encoding) || text.ascii_only?
      text = text.encode(Encoding::UTF_8) unless as_sent
      text.b.gsub(/[^A-Za-z0-9\-._~]/) { |byte| format("%%%02X", byte.ord) }
    end
  end
end
